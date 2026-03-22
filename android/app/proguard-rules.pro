# ProGuard rules for Seyal App
# Optimize and shrink the app size by stripping unused code and resources.

# Flutter rules (Standard)
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.editing.** { *; }

# Keep JNI signatures for Isar
-keep class dev.isar.isar_flutter_libs.** { *; }
-dontwarn dev.isar.isar_flutter_libs.**

# Google Fonts
-keep class com.google.fonts.** { *; }

# Google Play Core & Flutter Deferred Components (Fixes build error)
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**



# Add any additional rules below
