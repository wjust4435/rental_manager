# Flutter / R8 rules for Rental ERP
# Preserves Flutter engine, plugin reflection, and MainActivity while enabling full R8 obfuscation.
-keepattributes *Annotation*,EnclosingMethod,Signature,InnerClasses
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.wjust4435.rental_manager.MainActivity { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn com.google.android.play.core.**
