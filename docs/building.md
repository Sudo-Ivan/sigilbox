# Building Sigilbox

## Requirements

- Flutter 3.50.1, the version pinned in `tool/ci_flutter.sh` and the `Dockerfile`
- Android builds need a JDK that Gradle can run. JDK 21 works. JDK 27 does not yet, because Gradle cannot read those class files. If `java -version` is newer, point `JAVA_HOME` at a JDK 21 install before `flutter build apk`
- Linux builds need GTK 3 and libsecret (`libgtk-3-dev libsecret-1-dev` plus clang, cmake, ninja, pkg-config)
- Windows builds need Visual Studio with the desktop C++ workload
- iOS builds need Xcode on macOS

## Build and test

```sh
flutter pub get
flutter test
flutter run
```

Regenerate localization after editing ARB files and check the translation structure:

```sh
sh tool/gen_l10n.sh
python3 tool/l10n_check.py
```

Release builds:

```sh
flutter build apk --release
flutter build windows --release
flutter build ios --release --no-codesign
```

The Windows build writes the app under `build/windows/x64/runner/Release`.

Android release builds sign with the upload key from `android/key.properties`. Without that file the build fails, unless a build property explicitly allows unsigned output. iOS release builds are produced unsigned with `flutter build ios --release --no-codesign`. A signed store build needs an Apple signing identity that is not in this repository.

Redraw the brand marks and the launcher icons:

```sh
python3 tool/render_brand.py
dart run flutter_launcher_icons
```

## Linux packages

Build the Linux bundle first, then:

```sh
sh tool/package_appimage.sh
sh tool/package_flatpak.sh
```

The AppImage uses the upstream FUSE 3 type 2 runtime. The Flatpak uses the file chooser portal for import and export instead of direct filesystem access, and asks for network access for Steam and sync, secret service and notification access, and device access so the YubiKey hidraw nodes can be opened.

## Browser extension and relay

The extension and relay are TypeScript. The extension builds with pnpm and the relay with npm. See [extension/README.md](../extension/README.md) and [relay/README.md](../relay/README.md).

## Self hosting the web app

The container serves the web app and does not store vaults. Codes stay in the browser that opens the page.

```sh
podman build -t sigilbox:0.4.1 .
podman run --rm --read-only --cap-drop=ALL --security-opt=no-new-privileges --user 65532:65532 --tmpfs /tmp:rw,nosuid,nodev,noexec,size=32m -p 127.0.0.1:8080:8080 sigilbox:0.4.1
```

To use the same limits through compose:

```sh
podman compose up --build
```

The process listens on port 8080 as user 65532, with every capability dropped and a read only root filesystem. Put TLS in front of it before you publish it past localhost.

The build stage is Chainguard Wolfi. The runtime stage is Chainguard nginx, which has no shell. Web resources are copied into the image, including CanvasKit. The server denies framing, sets a same origin content security policy that allows WebAssembly from the same origin only, and allows the camera only for QR import. Release web builds omit source maps.

The container image is also published to `ghcr.io/sudo-ivan/sigilbox` by the release workflow.
