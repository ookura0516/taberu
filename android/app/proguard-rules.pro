# Flutter
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Google ML Kit text recognition（各言語スクリプトのモデルクラスを保持）
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.**

# ML Kit が言語別モデルを動的に参照するため、未使用警告を抑制
-keep class com.google.mlkit.vision.text.** { *; }

# Play Core（任意。未使用でも警告抑制）
-dontwarn com.google.android.play.core.**
