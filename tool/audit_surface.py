#!/usr/bin/env python3
"""Fail when a platform manifest asks for more access than Sigilbox uses."""

from pathlib import Path
import plistlib
import sys

ROOT = Path(__file__).resolve().parents[1]
ANDROID = ROOT / "android/app/src/main/AndroidManifest.xml"
IOS = ROOT / "ios/Runner/Info.plist"

ALLOWED_ANDROID = {
    "android.permission.CAMERA",
    "android.permission.USE_BIOMETRIC",
    "android.permission.VIBRATE",
    "android.permission.NFC",
    "android.permission.INTERNET",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.HIDE_OVERLAY_WINDOWS",
}
BANNED_ANDROID = {
    "android.permission.READ_EXTERNAL_STORAGE",
    "android.permission.WRITE_EXTERNAL_STORAGE",
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION",
    "android.permission.READ_CONTACTS",
    "android.permission.RECORD_AUDIO",
    "android.permission.READ_SMS",
    "android.permission.RECEIVE_SMS",
}
IOS_KEYS = {
    "NSCameraUsageDescription",
    "NSFaceIDUsageDescription",
    "NFCReaderUsageDescription",
    "NSLocalNetworkUsageDescription",
}


def permissions(text: str) -> set[str]:
    found = set()
    for line in text.splitlines():
        if "uses-permission" not in line or "android:name=" not in line:
            continue
        if 'tools:node="remove"' in line:
            continue
        found.add(line.split('android:name="', 1)[1].split('"', 1)[0])
    return found


def main() -> int:
    android = ANDROID.read_text()
    found = permissions(android)
    extra = found - ALLOWED_ANDROID
    banned = found & BANNED_ANDROID
    if extra or banned:
        print("Android permissions are outside the allow list:", sorted(extra | banned))
        return 1
    if 'android:allowBackup="true"' in android or "usesCleartextTraffic=\"true\"" in android:
        print("Android backup or cleartext traffic is enabled")
        return 1
    main = android.split('android:name=".MainActivity"', 1)[1].split("</activity>", 1)[0]
    if 'android:exported="false"' not in main:
        print("MainActivity must not be exported")
        return 1
    gradle = (ROOT / "android/app/build.gradle.kts").read_text()
    marker = "minSdk = maxOf(flutter.minSdkVersion, "
    if marker not in gradle or int(gradle.split(marker, 1)[1].split(")", 1)[0]) < 29:
        print("minSdk must be at least 29")
        return 1
    activity = (ROOT / "android/app/src/main/kotlin/dev/quad4/sigilbox/MainActivity.kt").read_text()
    if "setHideOverlayWindows" not in activity:
        print("MainActivity must hide overlay windows")
        return 1
    proguard = (ROOT / "android/app/proguard-rules.pro").read_text()
    if "android.util.Log" not in proguard or "assumenosideeffects" not in proguard:
        print("release builds must strip android.util.Log")
        return 1
    ios = IOS.read_text()
    for key in IOS_KEYS:
        if f"<key>{key}</key>" not in ios:
            print(f"iOS is missing {key}")
            return 1
    for name in ("Release", "DebugProfile"):
        path = ROOT / f"macos/Runner/{name}.entitlements"
        try:
            entitlements = plistlib.loads(path.read_bytes())
        except Exception as error:
            print(f"macOS {name} entitlements are not a valid plist: {error}")
            return 1
        for key in (
            "com.apple.security.app-sandbox",
            "com.apple.security.device.camera",
            "com.apple.security.network.client",
            "com.apple.security.network.server",
            "com.apple.security.files.user-selected.read-write",
        ):
            if entitlements.get(key) is not True:
                print(f"macOS {name} entitlements must set {key} to true")
                return 1
    print("permission surface matches the allow list")
    return 0


if __name__ == "__main__":
    sys.exit(main())
