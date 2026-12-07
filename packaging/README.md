# Packaging

## AppImage (CachyOS / Arch Linux)

Prerequisites on CachyOS:

```bash
sudo pacman -S --needed base-devel ninja cmake gtk3 gphoto2 libgphoto2 curl unzip
```

Then:

```bash
./tool/build_appimage.sh
```

Output: `dist/sony-enhanced-app-<version>-x86_64.AppImage`

The app loads `libgphoto2` at runtime via Dart FFI for USB/PTP control of
Canon, Nikon and Sony 1st-gen cameras. No root needed at runtime for USB;
add your user to the `camera`/`plugdev` group if the device is not accessible:

```bash
sudo usermod -aG plugdev $USER   # then re-login
```

## APK (Android)

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```
