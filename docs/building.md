# Building Sigilbox

## Requirements

- Flutter stable, the version pinned by `tool/ci_flutter.sh`
- Android builds need a JDK that Gradle can run. JDK 21 works. JDK 27 does not yet, because Gradle cannot read those class files. If `java -version` is newer, point `JAVA_HOME` at a JDK 21 install before `flutter build apk`
- Linux builds need GTK 3 and libsecret (`libgtk-3-dev libsecret-1-dev` plus clang, cmake, ninja, pkg-config)
- Windows builds need Visual Studio with the desktop C++ workload
- iOS builds need Xcode on macOS

## Build and test

```bash
flutter pub get
flutter test
flutter run
```

Regenerate localization after editing ARB files with `sh tool/gen_l10n.sh`. Check translation structure with `python3 tool/l10n_check.py`.

Windows release builds: `flutter build windows --release` writes the app under `build/windows/x64/runner/Release`.

Android release builds sign with the upload key from `android/key.properties`. Without that file the build fails, unless a build property explicitly allows unsigned output. iOS release builds are produced unsigned with `flutter build ios --release --no-codesign`. A signed store build needs an Apple signing identity that is not in this repository.

Redraw the brand marks with `python3 tool/render_brand.py`, then `dart run flutter_launcher_icons`.

## Linux packages

Build the Linux bundle first, then:

```bash
sh tool/package_appimage.sh
sh tool/package_flatpak.sh
```

The AppImage uses the upstream FUSE 3 type 2 runtime. The Flatpak uses the file chooser portal for import and export instead of direct filesystem access, and asks for network access for Steam and sync, secret service and notification access, and device access so the YubiKey hidraw nodes can be opened.

## Browser extension and relay

The extension and relay are TypeScript and build with npm. See [extension/README.md](../extension/README.md) and [relay/README.md](../relay/README.md).

## Self hosting the web app

The container serves the web app and does not store vaults. Codes stay in the browser that opens the page.

```bash
podman build -t sigilbox:0.4.0 .
podman run --rm --read-only --cap-drop=ALL --security-opt=no-new-privileges --user 65532:65532 --tmpfs /tmp:rw,nosuid,nodev,noexec,size=32m -p 127.0.0.1:8080:8080 sigilbox:0.4.0
```

`podman compose up --build` uses the same limits. The process listens on port 8080 as user 65532, with every capability dropped and a read only root filesystem. Put TLS in front of it before you publish it past localhost.

The build stage is Chainguard Wolfi. The runtime stage is Chainguard nginx, which has no shell. Web resources are copied into the image, including CanvasKit. The server denies framing, sets a same origin content security policy that allows WebAssembly from the same origin only, and allows the camera only for QR import. Release web builds omit source maps.

The container image is also published to `ghcr.io/sudo-ivan/sigilbox` by the release workflow.
