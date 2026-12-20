# Flutter & R8 ProGuard Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Ignore optional Play Core deferred components
-dontwarn com.google.android.play.core.**

# Keep Kotlin & Coroutines metadata
-dontwarn kotlin.**
-keepclassmembers class kotlinx.coroutines.** { *; }

# Keep Supabase / app_links / sqflite / share_plus / flutter_contacts
-keep class com.tekartik.sqflite.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }
-keep class co.quis.flutter_contacts.** { *; }
-keep class com.llfbandit.app_links.** { *; }
