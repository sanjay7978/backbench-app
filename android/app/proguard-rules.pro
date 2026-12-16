# google_mlkit_text_recognition references the optional non-Latin script
# recognisers; we only bundle Latin (smaller APK), so tell R8 they are absent.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
