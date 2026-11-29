package dev.quad4.sigilbox

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import android.nfc.NfcAdapter
import android.nfc.tech.IsoDep
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicReference

class HardwareKey(private val activity: FlutterFragmentActivity) {
    fun hmac(challenge: ByteArray, slot: Int): ByteArray {
        val usb = activity.getSystemService(UsbManager::class.java)
        val device = usb?.deviceList?.values?.firstOrNull { it.vendorId == YUBICO }
        if (usb != null && device != null) {
            val permitted = if (usb.hasPermission(device)) device else request(usb, device)
            return usbHmac(usb, permitted, challenge, slot)
        }
        return nfcHmac(challenge, slot)
    }

    private fun request(usb: UsbManager, device: UsbDevice): UsbDevice {
        val latch = CountDownLatch(1)
        val granted = AtomicReference(false)
        val action = "${activity.packageName}.USB_KEY"
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                granted.set(intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false))
                latch.countDown()
            }
        }
        val filter = IntentFilter(action)
        if (Build.VERSION.SDK_INT >= 33) {
            activity.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            activity.registerReceiver(receiver, filter)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        val pending = PendingIntent.getBroadcast(activity, 0, Intent(action), flags)
        try {
            usb.requestPermission(device, pending)
            if (!latch.await(30, TimeUnit.SECONDS) || !granted.get()) {
                throw IllegalStateException("USB permission was not granted")
            }
            return device
        } finally {
            activity.unregisterReceiver(receiver)
        }
    }

    private fun usbHmac(usb: UsbManager, device: UsbDevice, challenge: ByteArray, slot: Int): ByteArray {
        val connection = usb.openDevice(device) ?: throw IllegalStateException("The hardware key could not be opened")
        try {
            for (index in 0 until device.interfaceCount) {
                val iface = device.getInterface(index)
                if (iface.interfaceClass != UsbConstants.USB_CLASS_HID) continue
                if (!connection.claimInterface(iface, true)) continue
                try {
                    return hidExchange(connection, iface.id, challenge, slot)
                } catch (_: IllegalStateException) {
                    continue
                } finally {
                    connection.releaseInterface(iface)
                }
            }
        } finally {
            connection.close()
        }
        throw IllegalStateException("The hardware key did not answer")
    }

    private fun hidExchange(
        connection: android.hardware.usb.UsbDeviceConnection,
        interfaceNumber: Int,
        challenge: ByteArray,
        slot: Int,
    ): ByteArray {
        val frame = ByteArray(70)
        val length = challenge.size.coerceAtMost(64)
        System.arraycopy(challenge, 0, frame, 0, length)
        frame[64] = if (slot == 1) 0x30 else 0x38
        val crc = crc16(frame, 64)
        frame[65] = (crc and 0xff).toByte()
        frame[66] = ((crc shr 8) and 0xff).toByte()
        sendFeature(connection, interfaceNumber, dummy())
        for (seq in 0 until 10) {
            val report = ByteArray(8)
            System.arraycopy(frame, seq * 7, report, 0, 7)
            val keep = seq == 0 || seq == 9 || report.copyOf(7).any { it != 0.toByte() }
            if (!keep) continue
            report[7] = (0x80 or seq).toByte()
            sendFeature(connection, interfaceNumber, report)
        }
        val assembled = ByteArray(20)
        var filled = 0
        var expect = 0
        val deadline = System.currentTimeMillis() + 20000
        while (System.currentTimeMillis() < deadline && expect < 3) {
            val report = readFeature(connection, interfaceNumber)
            val status = report[7].toInt() and 0xff
            if (status and 0x20 != 0) {
                Thread.sleep(80)
                continue
            }
            if (status and 0x40 == 0 || (status and 0x1f) != expect) {
                Thread.sleep(20)
                continue
            }
            val take = if (expect == 2) 6 else 7
            System.arraycopy(report, 0, assembled, filled, take)
            filled += take
            expect += 1
        }
        if (filled < 20) throw IllegalStateException("The hardware key did not answer")
        return assembled
    }

    private fun sendFeature(
        connection: android.hardware.usb.UsbDeviceConnection,
        interfaceNumber: Int,
        report: ByteArray,
    ) {
        val sent = connection.controlTransfer(0x21, 0x09, 0x0300, interfaceNumber, report, report.size, 1000)
        if (sent < 0) throw IllegalStateException("The hardware key rejected the challenge")
    }

    private fun readFeature(
        connection: android.hardware.usb.UsbDeviceConnection,
        interfaceNumber: Int,
    ): ByteArray {
        val report = ByteArray(8)
        val read = connection.controlTransfer(0xA1, 0x01, 0x0300, interfaceNumber, report, report.size, 1000)
        if (read < 0) throw IllegalStateException("The hardware key did not answer")
        return report
    }

    private fun nfcHmac(challenge: ByteArray, slot: Int): ByteArray {
        val adapter = NfcAdapter.getDefaultAdapter(activity)
            ?: throw IllegalStateException("NFC is not available")
        val latch = CountDownLatch(1)
        val mac = AtomicReference<ByteArray>()
        val failure = AtomicReference<String>()
        activity.runOnUiThread {
            adapter.enableReaderMode(
                activity,
                { tag ->
                    try {
                        val iso = IsoDep.get(tag) ?: throw IllegalStateException("Hold a hardware key on the phone")
                        iso.connect()
                        iso.timeout = 20000
                        val aid = byteArrayOf(0xA0.toByte(), 0x00, 0x00, 0x05, 0x27, 0x20, 0x01)
                        checkStatus(iso.transceive(command(0x00, 0xA4, 0x04, 0x00, aid)))
                        val p1 = if (slot == 1) 0x30 else 0x38
                        val response = iso.transceive(command(0x00, 0x01, p1, 0x00, challenge))
                        checkStatus(response)
                        mac.set(response.copyOf(20))
                    } catch (error: Exception) {
                        failure.set(error.message ?: "Hardware key was not read")
                    } finally {
                        latch.countDown()
                    }
                },
                NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK,
                null,
            )
        }
        try {
            if (!latch.await(30, TimeUnit.SECONDS)) {
                throw IllegalStateException("The hardware key did not answer")
            }
            return mac.get() ?: throw IllegalStateException(failure.get() ?: "Hardware key was not read")
        } finally {
            activity.runOnUiThread { adapter.disableReaderMode(activity) }
        }
    }

    private fun command(cla: Int, ins: Int, p1: Int, p2: Int, data: ByteArray): ByteArray {
        val out = ByteArray(5 + data.size + 1)
        out[0] = cla.toByte()
        out[1] = ins.toByte()
        out[2] = p1.toByte()
        out[3] = p2.toByte()
        out[4] = data.size.toByte()
        System.arraycopy(data, 0, out, 5, data.size)
        return out
    }

    private fun checkStatus(response: ByteArray) {
        if (response.size < 22) throw IllegalStateException("The hardware key rejected the challenge")
        val sw1 = response[response.size - 2].toInt() and 0xff
        val sw2 = response[response.size - 1].toInt() and 0xff
        if (sw1 != 0x90 || sw2 != 0x00) {
            throw IllegalStateException("The hardware key rejected the challenge")
        }
    }

    private fun dummy(): ByteArray {
        val report = ByteArray(8)
        report[7] = 0x8f.toByte()
        return report
    }

    private fun crc16(bytes: ByteArray, size: Int): Int {
        val table = intArrayOf(
            0x0000, 0x1081, 0x2102, 0x3183,
            0x4204, 0x5285, 0x6306, 0x7387,
            0x8408, 0x9489, 0xa50a, 0xb58b,
            0xc60c, 0xd68d, 0xe70e, 0xf78f,
        )
        var crc = 0xffff
        for (index in 0 until size) {
            var value = bytes[index].toInt() and 0xff
            crc = (crc shr 4) xor table[(crc xor value) and 0x0f]
            value = value shr 4
            crc = (crc shr 4) xor table[(crc xor value) and 0x0f]
        }
        return crc and 0xffff
    }

    companion object {
        private const val YUBICO = 0x1050
    }
}
