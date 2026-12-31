# TensorFlow Lite Model Requirement

MarineID requires a **real** on-device MobileNetV2 classifier.

## Files expected

| File | Purpose |
|------|---------|
| `assets/models/marine_species.tflite` | Trained TFLite model (YOU must train/export this) |
| `assets/models/labels.txt` | 29 class labels (included, one per line) |

## Labels (29 AI-supported species)

See `../../../Downloads/MarineID_Flutter_Project/MarineID_Complete/assets/models/labels.txt`. Each line is a `modelLabel` matching `species_seed.json`.

## How to train (transfer learning)

1. Collect 50–200 images per class (29 classes) from your own photos, licensed datasets, or university resources.
2. Use TensorFlow / Keras MobileNetV2:
   - Input: 224×224 RGB
   - Preprocess: scale to [-1, 1]
   - Head: Dense(29, softmax)
3. Export:
   ```python
   converter = tf.lite.TFLiteConverter.from_keras_model(model)
   tflite_model = converter.convert()
   open('marine_species.tflite', 'wb').write(tflite_model)
   ```
4. Place `marine_species.tflite` in `assets/models/`.
5. Ensure `pubspec.yaml` lists:
   ```yaml
   - assets/models/marine_species.tflite
   - assets/models/labels.txt
   ```
6. Rebuild the app.

## Behaviour without the model

The app loads labels and shows a clear error: model not found.
It does **not** invent or hardcode identification results.

## Note for CSM3114 demonstration

Document your training dataset, accuracy metrics, and responsible-AI handling
(confidence threshold, user confirmation before saving a sighting).
