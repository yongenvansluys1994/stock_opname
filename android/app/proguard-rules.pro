## Flutter Wrapper - DON'T OBFUSCATE FLUTTER
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.common.** { *; }

# Don't warn about missing Flutter classes
-dontwarn io.flutter.**
-dontwarn io.flutter.embedding.**

## Dart Generated Code
-keep class **.GeneratedPluginRegistrant { *; }

## GetX - IMPORTANT for state management
-keep class com.get.** { *; }
-keepclassmembers class * extends com.get.GetxController { *; }
-dontwarn com.get.**

## HTTP/OkHttp
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-keep class okio.** { *; }

## Share Plus Plugin
-keep class dev.fluttercommunity.plus.share.** { *; }
-keep class androidx.core.content.FileProvider { *; }

## Path Provider Plugin
-keep class io.flutter.plugins.pathprovider.** { *; }

## Excel Package
-keep class excel.** { *; }
-keep class org.apache.poi.** { *; }
-dontwarn org.apache.poi.**

## GetStorage
-keep class io.github.ponnamkarthik.toast.** { *; }

## Keep your app package
-keep class com.yb.stockopname.stock_opname.** { *; }

## Keep all native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

## Keep all enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

## Keep Parcelable
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

## Keep Serializable
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

## Gson (if used)
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

## Keep crash reports readable
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

## General Android
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Application
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.content.ContentProvider
-keep public class * extends android.view.View

## AndroidX
-keep class androidx.** { *; }
-keep interface androidx.** { *; }
-dontwarn androidx.**

## Kotlin
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.**
-keepclassmembers class **$WhenMappings {
    <fields>;
}
-keepclassmembers class kotlin.Metadata {
    public <methods>;
}

## Disable optimization for now (safer)
-dontoptimize
-dontpreverify
