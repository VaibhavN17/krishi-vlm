# Sugarcane Leaf Disease Models (`model/`)

Standalone shareable bundle of all trained and quantized **EfficientNetV2B0** models and inference metadata for sugarcane leaf disease classification.

## Included Files

| File | Format / Variant | Size | Notes |
| :--- | :--- | :---: | :--- |
| `sugarcane_model.keras` | Keras Float32 | ~55.6 MB | Reference calibrated Keras model |
| `sugarcane_fp16.tflite` | TFLite Float16 | ~11.3 MB | Default mobile app model (best TFLite accuracy) |
| `sugarcane_dynamic.tflite` | TFLite Dynamic Range | ~6.3 MB | Weight-only quantized TFLite model |
| `sugarcane_int8.tflite` | TFLite Full Integer (INT8) | ~6.8 MB | Representative-dataset quantized TFLite model |
| `labels.json` | JSON Array | 61 B | `["Healthy", "Mosaic", "RedRot", "Rust", "Yellow"]` |
| `model_meta.json` | JSON Metadata | 531 B | Input shape, preprocessing, temperature `T`, threshold `0.7` |

## Inference Contract (`model_meta.json`)

- **Input shape:** `[1, 224, 224, 3]` (`float32`, `RGB`)
- **Preprocessing:** Apply EXIF orientation, center-crop a `1:1` square (`min(width, height)`), resize to `224 × 224`, and pass **raw `0.0 – 255.0` pixel values** (do **not** divide by `255.0`; normalization and temperature scaling `T = 0.6212585641187648` are embedded inside the exported graph).
- **Output:** `[1, 5]` calibrated Softmax probabilities matching `labels.json`. Predictions below `0.70` are treated as `uncertain`.
