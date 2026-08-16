# Flutter-specific ProGuard rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep HTTP client classes
-keep class org.apache.http.** { *; }
-dontwarn org.apache.http.**

# Keep Gson / JSON serialization models (if added later)
-keepattributes Signature
-keepattributes *Annotation*
