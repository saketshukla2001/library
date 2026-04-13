######################################################
# Razorpay
######################################################
-keep class com.razorpay.** { *; }
-dontwarn proguard.annotation.**

######################################################
# Flutter / Play Core
######################################################
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.apps.nbu.paisa.inapp.client.api.**
-dontwarn com.google.android.gms.**

######################################################
# Flutter Engine
######################################################
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

######################################################
# Kotlin
######################################################
-keep class kotlin.Metadata { *; }

######################################################
# Android Components
######################################################
-keep class * extends android.app.Activity
-keep class * extends android.app.Application
-keep class * extends android.app.Service
-keep class * extends android.content.BroadcastReceiver
-keep class * extends android.content.ContentProvider
