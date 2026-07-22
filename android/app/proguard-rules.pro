# ExoPlayer (used by just_audio)
-keep class com.google.android.exoplayer2.** { *; }
-keep interface com.google.android.exoplayer2.** { *; }

# just_audio plugin
-keep class com.ryanheise.just_audio.** { *; }

# Flutter plugin registration
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.engine.FlutterEngine { *; }
-keep class io.flutter.embedding.engine.FlutterJNI { *; }

# Prevent obfuscation of method names used by reflection
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}