package dev.quad4.sigilbox

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.spec.GCMParameterSpec

// wraps the biometric-unlock copy of the vault key in an Android Keystore
// key that only works inside a successful BiometricPrompt. the keystore key
// never leaves the device and dies when the enrolled biometrics change, so
// the wrapped copy is useless anywhere else.
class BioKey(private val activity: FlutterFragmentActivity) {
    companion object {
        private const val ALIAS = "sigilbox.bio.v2"
        private const val STORE = "AndroidKeyStore"
        private const val PREFS = "sigilbox_bio"
        private const val FIELD_IV = "iv"
        private const val FIELD_BLOB = "blob"
        private const val TRANSFORM = "AES/GCM/NoPadding"
    }

    private fun keyStore(): KeyStore = KeyStore.getInstance(STORE).apply { load(null) }

    private fun prefs() = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun status(): Map<String, Any> {
        val manager = BiometricManager.from(activity)
        val check = manager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)
        val hasKey = try {
            keyStore().containsAlias(ALIAS)
        } catch (error: Exception) {
            false
        }
        return mapOf(
            "available" to (check != BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE),
            "strong" to (check == BiometricManager.BIOMETRIC_SUCCESS),
            "enrolled" to (check == BiometricManager.BIOMETRIC_SUCCESS),
            "hasKey" to (hasKey && storedBlob() != null),
        )
    }

    private fun storedBlob(): Pair<ByteArray, ByteArray>? {
        val iv = prefs().getString(FIELD_IV, null)
        val blob = prefs().getString(FIELD_BLOB, null)
        if (iv == null || blob == null) return null
        return try {
            Base64.decode(iv, Base64.NO_WRAP) to Base64.decode(blob, Base64.NO_WRAP)
        } catch (error: Exception) {
            null
        }
    }

    private fun createKey() {
        val store = keyStore()
        store.deleteEntry(ALIAS)
        val purpose = KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        val builder = KeyGenParameterSpec.Builder(ALIAS, purpose)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)
            .setRandomizedEncryptionRequired(true)
        if (Build.VERSION.SDK_INT >= 30) {
            builder.setUserAuthenticationParameters(
                0,
                KeyProperties.AUTH_BIOMETRIC_STRONG,
            )
        } else {
            // api 29 has no setUserAuthenticationParameters. a validity of
            // -1 there means the key needs a fresh biometric for every use
            @Suppress("DEPRECATION")
            builder.setUserAuthenticationValidityDurationSeconds(-1)
        }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, STORE)
        val strongbox = activity.packageManager.hasSystemFeature(
            PackageManager.FEATURE_STRONGBOX_KEYSTORE,
        )
        if (strongbox) {
            try {
                generator.init(builder.setIsStrongBoxBacked(true).build())
                generator.generateKey()
                return
            } catch (error: Exception) {
                // StrongBoxUnavailableException and friends: fall back to a
                // normal tee key rather than failing the enrollment
                store.deleteEntry(ALIAS)
            }
        }
        generator.init(builder.setIsStrongBoxBacked(false).build())
        generator.generateKey()
    }

    fun enroll(dek: ByteArray, result: MethodChannel.Result) {
        try {
            createKey()
            val key = keyStore().getKey(ALIAS, null)
            val cipher = Cipher.getInstance(TRANSFORM)
            cipher.init(Cipher.ENCRYPT_MODE, key)
            prompt(result, cipher, "Turn on biometric unlock") { authed ->
                val encrypted = authed.doFinal(dek)
                prefs().edit()
                    .putString(FIELD_IV, Base64.encodeToString(authed.iv, Base64.NO_WRAP))
                    .putString(FIELD_BLOB, Base64.encodeToString(encrypted, Base64.NO_WRAP))
                    .apply()
                true
            }
        } catch (error: Exception) {
            result.error("failed", error.message, null)
        }
    }

    fun unlock(result: MethodChannel.Result) {
        val stored = storedBlob()
        if (stored == null) {
            result.error("notEnrolled", "Biometric unlock is not set up", null)
            return
        }
        try {
            val key = keyStore().getKey(ALIAS, null)
            if (key == null) {
                result.error("notEnrolled", "Biometric unlock is not set up", null)
                return
            }
            val cipher = Cipher.getInstance(TRANSFORM)
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, stored.first))
            prompt(result, cipher, "Unlock Sigilbox") { authed ->
                Base64.encodeToString(authed.doFinal(stored.second), Base64.NO_WRAP)
            }
        } catch (error: KeyPermanentlyInvalidatedException) {
            clear()
            result.error("keyInvalidated", "Biometrics changed on this device", null)
        } catch (error: Exception) {
            result.error("failed", error.message, null)
        }
    }

    fun clear() {
        try {
            keyStore().deleteEntry(ALIAS)
        } catch (error: Exception) {
            // a keystore that cannot be opened has nothing to delete
        }
        prefs().edit().clear().apply()
    }

    private fun prompt(
        result: MethodChannel.Result,
        cipher: Cipher,
        title: String,
        work: (Cipher) -> Any?,
    ) {
        var delivered = false
        fun deliver(block: () -> Unit) {
            if (!delivered) {
                delivered = true
                block()
            }
        }
        val callback = object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(
                authResult: BiometricPrompt.AuthenticationResult,
            ) {
                val authed = authResult.cryptoObject?.cipher
                if (authed == null) {
                    deliver { result.error("failed", "The prompt gave no cipher", null) }
                    return
                }
                try {
                    val value = work(authed)
                    deliver { result.success(value) }
                } catch (error: Exception) {
                    deliver { result.error("failed", error.message, null) }
                }
            }

            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                val code = when (errorCode) {
                    BiometricPrompt.ERROR_LOCKOUT,
                    BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> "lockout"
                    BiometricPrompt.ERROR_NO_BIOMETRICS -> "notEnrolled"
                    else -> "cancelled"
                }
                deliver { result.error(code, errString.toString(), null) }
            }
        }
        try {
            val executor = ContextCompat.getMainExecutor(activity)
            val biometricPrompt = BiometricPrompt(activity, executor, callback)
            val info = BiometricPrompt.PromptInfo.Builder()
                .setTitle(title)
                .setNegativeButtonText("Cancel")
                .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                .build()
            biometricPrompt.authenticate(info, BiometricPrompt.CryptoObject(cipher))
        } catch (error: Exception) {
            deliver { result.error("failed", error.message, null) }
        }
    }
}
