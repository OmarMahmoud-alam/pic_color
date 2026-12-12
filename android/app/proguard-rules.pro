# Flutter / Dart
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Google Play Core (deferred components) referenced by Flutter's engine
-dontwarn com.google.android.play.core.**
