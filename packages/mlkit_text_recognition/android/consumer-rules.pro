# Keep no-arg constructors for Firebase/ML Kit ComponentRegistrar implementations
# discovered reflectively by ComponentDiscovery under R8 full mode.
-keepclassmembers class * implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}
