# Seyal — Technical Specification & Optimizations

Seyal is a high-performance, local-first daily task manager built with Flutter. This project focuses on a minimal app footprint, 120 FPS UI performance, and aggressive binary optimization.

---

## 🛠️ Architecture & Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (SDK >= 3.3.0)
- **State Management**: [Riverpod](https://riverpod.dev/) (NotifierProvider/AsyncNotifier)
- **Database Engine**: [Isar](https://isar.dev/) (Native-bound C++ storage architecture)
- **Theme Engine**: Custom Neumorphic System with `flutter_inset_box_shadow`
- **Notifications**: `flutter_local_notifications` with scheduled background execution and timezone handling.

---

## 🚀 Performance & Size Optimizations

To achieve a production-ready binary with the smallest possible size (**~12–15MB per APK**), the following technical strategies are enforced:

### 1. Binary Shrinking (R8/ProGuard)

The project uses advanced [ProGuard/R8](android/app/proguard-rules.pro) rules to:

- Strip out dead code from both Java/Kotlin and Dart sources.
- Exclude unused dynamic features (like Google Play Store split compatibility) via `-dontwarn` rules.
- Heavily minify internal class names to reduce string overhead.

### 2. ABI Filtering & Splitting

By using architectural splitting, Seyal avoids "Fat APKs". The build process generates separate binaries for:

- `arm64-v8a` (Modern ARM64 devices)
- `armeabi-v7a` (Legacy 32-bit ARM devices)
  This ensures users only download the specific native code they need, reducing the download size by over **50%**.

### 3. Icon Tree-Shaking

Flutter's compiler analyzes every icon used in the UI. Only the binary data for those specific glyphs is included in the final font asset, shrinking `MaterialIcons` from **1.6MB** to roughly **3KB**.

### 4. Precision Debug Mapping

Release builds are compiled with `--split-debug-info`. This moves all debug symbols and stack trace mappings into separate external files, preventing them from bloating the executable while still allowing for crash log symbolication in the future.

---

## 🏗️ Technical Setup & Build

To reproduce the highly optimized release binaries:

```bash
# 1. Clean the environment
flutter clean

# 2. Get dependencies and generate code (if applicable)
flutter pub get

# 3. Build optimized split APKs
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols
```

### Build Artifact Locations:

- **Release APKs**: `build/app/outputs/flutter-apk/`
- **Mapping Files**: `build/app/outputs/mapping/release/`
