# Keep no-arg constructors for Firebase/ML Kit ComponentRegistrar implementations
# discovered reflectively by ComponentDiscovery under R8 full mode.
-keepclassmembers class * implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}

# Keep no-arg constructors for RoomDatabase implementations (e.g. WorkDatabase_Impl
# used by WorkManager) discovered reflectively by Room under R8 full mode.
-keepclassmembers class * extends androidx.room.RoomDatabase {
    public <init>();
}

# Prevent R8 field-value propagation from folding `zzahs.zza` / `zzahu.zza` to
# `true` before `Random.<init>()` calls `setSeed()`, which otherwise throws
# `UnsupportedOperationException: Setting the seed on the shared Random object is not permitted`.
-keep class com.google.android.gms.internal.mlkit_entity_extraction.zzah* { *; }
