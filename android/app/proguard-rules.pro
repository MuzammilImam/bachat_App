# Keep Flutter embedding & plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class com.example.bachat_app.** { *; }

# Keep JNI / sqlite3 native bindings used by Drift & jni_flutter
-keep class com.github.dart_lang.jni.** { *; }
-keepclassmembers class * {
    native <methods>;
}
-dontwarn java.lang.invoke.*
-dontwarn org.codehaus.mojo.**
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
