# Keep all TensorFlow Lite classes
-keep class org.tensorflow.** { *; }
-dontwarn org.tensorflow.**

# Keep GPU delegate (even if not used directly)
-keep class org.tensorflow.lite.gpu.** { *; }
