# Keep Room generated code and entity metadata
-keep class * extends androidx.room.RoomDatabase
-keep @androidx.room.Entity class *
-dontwarn androidx.room.paging.**

# ZXing
-keep class com.google.zxing.** { *; }

# ML Kit
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Keep kotlinx.coroutines debug internals in release builds safe
-dontwarn kotlinx.coroutines.debug.**
