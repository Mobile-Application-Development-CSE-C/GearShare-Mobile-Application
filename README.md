# GearShare – Experiment 1 (Flutter, no Android Studio)

## 1. Install Flutter SDK (Windows)
1. Install Git for Windows: https://git-scm.com/download/win
2. Download the Flutter SDK zip from https://docs.flutter.dev/get-started/install/windows and extract to `C:\src\flutter` (NOT inside Program Files).
3. Add to PATH: Start > "Edit environment variables for your account" > Path > New > `C:\src\flutter\bin`. Reopen the terminal and check: `flutter --version`

## 2. VS Code extensions
Install **Flutter** (also installs **Dart**) from the Extensions tab (Ctrl+Shift+X).

## 3. Android SDK without Android Studio
1. Install JDK 17 (e.g. Temurin): https://adoptium.net
2. Download "Command line tools only" from https://developer.android.com/studio#command-line-tools-only
3. Extract so the path becomes: `C:\Android\cmdline-tools\latest\bin\sdkmanager.bat`
   (the inner folder must be renamed to `latest`)
4. Set environment variables:
   - `ANDROID_HOME` = `C:\Android`
   - Add to Path: `C:\Android\cmdline-tools\latest\bin` and `C:\Android\platform-tools`
5. In a NEW terminal:
```
sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
flutter config --android-sdk C:\Android
flutter doctor --android-licenses
```

## 4. Phone setup (USB debugging)
1. Settings > About phone > tap **Build number** 7 times.
2. Settings > Developer options > turn on **USB debugging**.
3. Connect via USB, allow the "Trust this computer" prompt.
4. Check: `adb devices` (should list your phone) and `flutter devices`

## 5. Check installation
```
flutter doctor
```
(Visual Studio / Chrome warnings can be ignored; Android toolchain must be ✔.)

## 6. Create project and add the code
```
flutter create --platforms=android gearshare
cd gearshare
```
Copy the `lib/` folder and `pubspec.yaml` from this zip over the generated ones, and copy `assets/`.

## 7. Run
```
flutter pub get
flutter run
```
Press `r` for hot reload, `q` to quit.

## Troubleshooting
- Phone not detected: try another cable, set USB mode to "File transfer", run `adb kill-server` then `adb devices`.
