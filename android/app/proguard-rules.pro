# google_mlkit_text_recognition references the optional non-Latin script
# recognisers; we only bundle Latin (smaller APK), so tell R8 they are absent.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit discovers its components by reflection (ComponentRegistrar
# constructors). R8 removed them in release builds, which broke image
# labeling and face detection ("Could not instantiate ...Registrar").
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_** { *; }
-keep class com.google_mlkit_** { *; }

# flutter_onnxruntime (TinyCLIP scene model) calls ONNX Runtime by JNI.
-keep class ai.onnxruntime.** { *; }
