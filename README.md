# Sugarcane Leaf Doctor (Krishi VLM)

An offline-first, trilingual (**Marathi**, **Hindi**, **English**) Flutter mobile application and on-device deep-learning bundle for diagnosing sugarcane leaf diseases in the field, built with a temperature-calibrated **EfficientNetV2B0** TensorFlow Lite model trained on Kaggle.

---

## Table of Contents

- [1. Overview](#1-overview)
- [2. Machine Learning Pipeline (`sugarcane-leaf-disease-kaggle.ipynb`)](#2-machine-learning-pipeline-sugarcane-leaf-disease-kaggleipynb)
  - [2.1 Dataset & Leakage-Free Splitting](#21-dataset--leakage-free-splitting)
  - [2.2 Preprocessing & Data Augmentation](#22-preprocessing--data-augmentation)
  - [2.3 Model Architecture & Two-Stage Training](#23-model-architecture--two-stage-training)
  - [2.4 Test Set Evaluation (Keras Float Model)](#24-test-set-evaluation-keras-float-model)
  - [2.5 Confidence Calibration (Temperature Scaling)](#25-confidence-calibration-temperature-scaling)
  - [2.6 TFLite Export & Quantization Benchmarks](#26-tflite-export--quantization-benchmarks)
- [3. Mobile App Features](#3-mobile-app-features)
- [4. Project Structure](#4-project-structure)
- [5. Setup & Running](#5-setup--running)
- [6. Model Inference Contract](#6-model-inference-contract)

---

## 1. Overview

Sugarcane Leaf Doctor enables farmers and field extension workers in Maharashtra and across India to scan sugarcane leaves **completely offline** using a smartphone camera or gallery photo, inspect **4×4 occlusion AI focus heatmaps**, listen to voice-guided advisories in **मराठी (`mr`)**, **हिंदी (`hi`)**, or **English (`en`)**, compute exact **Guntha / Acre** spray quantities, and consult an offline/online **Agri-Chat** assistant.

All plant-pathology advisories are aligned with **MPKV Rahuri** and **VSI Pune** recommendations (including **Co 86032**, **CoM 0265**, replacing Red Rot–susceptible **CoC 671**, ratoon / **खोडवा** management, 50–52°C hot-water sett treatment, and explicit warnings that antibiotics do **not** cure fungal or viral sugarcane diseases).

---

## 2. Machine Learning Pipeline (`sugarcane-leaf-disease-kaggle.ipynb`)

The model was trained in [sugarcane-leaf-disease-kaggle.ipynb](sugarcane-leaf-disease-kaggle.ipynb) using **TensorFlow 2.21.0** and **Keras 3.13.2** on Kaggle dual GPUs (`SEED = 42`).

### 2.1 Dataset & Leakage-Free Splitting

- **Source dataset:** `nirmalsankalana/sugarcane-leaf-disease-dataset` (originally from Daphal & Koli), covering **5 classes** (**2,521** raw images):
  | Class | Raw Images |
  | :--- | :---: |
  | `Healthy` | 522 |
  | `Mosaic` | 462 |
  | `RedRot` | 518 |
  | `Rust` | 514 |
  | `Yellow` | 505 |
- **Exact deduplication:** Removed **210** byte-identical MD5 duplicates, leaving **2,311** unique files.
- **Near-duplicate grouping:** Computed 8×8 grayscale perceptual difference hashes (`dhash`, Hamming distance `<= 6`) to group augmented/cropped shots of the same leaf into **2,253 unique leaf clusters**.
- **Group-aware 70 / 15 / 15 split (`GroupShuffleSplit`):** Ensures augmented or near-duplicate shots of the same physical leaf never leak across splits:
  - **Train:** `1,622` images
  - **Validation:** `349` images
  - **Test:** `340` images

### 2.2 Preprocessing & Data Augmentation

- **Input preprocessing (`load`):** Decode RGB (`channels=3`), center-crop a `1:1` square (`min(height, width)`), resize to **`224 × 224`**, and cast to `float32` in the **`0.0 – 255.0`** range (ImageNet normalization is built into the backbone via `include_preprocessing=True`).
- **Training augmentation (`BATCH = 32`):**
  - `RandomFlip("horizontal_and_vertical")`
  - `RandomRotation(0.15)`
  - `RandomZoom(0.15)`
  - `RandomTranslation(0.08, 0.08)`
  - `RandomContrast(0.10)`
  - `RandomBrightness(0.10, value_range=(0, 255))`

### 2.3 Model Architecture & Two-Stage Training

- **Backbone:** `EfficientNetV2B0` (`weights="imagenet"`, `include_top=False`, `include_preprocessing=True`)
- **Head:** `GlobalAveragePooling2D` → `Dropout(0.3)` → `Dense(5, name="logits")`
- **Loss:** `CategoricalCrossentropy(from_logits=True, label_smoothing=0.1)`

| Stage | Trainable Layers | Optimizer & Schedule | Epochs | Final Metrics |
| :--- | :--- | :--- | :---: | :--- |
| **Stage 1 (Head)** | Classification head only (`base.trainable = False`) | `Adam(1e-3)` | 8 | `accuracy: 0.7978`, `val_accuracy: 0.7966`, `val_loss: 0.8276` |
| **Stage 2 (Fine-tuning)** | Top ~40% of backbone (`layers[int(0.6 * N):]`), all `BatchNormalization` layers kept frozen | `Adam(1e-4)`, `EarlyStopping(patience=5, restore_best_weights=True)`, `ReduceLROnPlateau(factor=0.3, patience=2, min_lr=1e-6)` | 20 | `accuracy: 0.9766`, `val_accuracy: 0.9513`, `val_loss: 0.5160` (best `val_loss: 0.5122` at epoch 18) |

### 2.4 Test Set Evaluation (Keras Float Model)

Evaluated on the **340** unseen group-split test images:

| Class | Precision | Recall | F1-Score | Support |
| :--- | :---: | :---: | :---: | :---: |
| `Healthy` | 0.9341 | 0.9551 | 0.9444 | 89 |
| `Mosaic` | 0.8772 | 0.9091 | 0.8929 | 55 |
| `RedRot` | 0.9730 | 0.9730 | 0.9730 | 74 |
| `Rust` | 0.9608 | 0.9800 | 0.9703 | 50 |
| `Yellow` | 0.9701 | 0.9028 | 0.9353 | 72 |
| **Overall / Macro Avg** | **0.9430** | **0.9440** | **0.9432** | **340** |
| **Weighted Avg / Accuracy** | **0.9449** | **0.9441** | **0.9442** | **340** |

### 2.5 Confidence Calibration (Temperature Scaling)

Raw logits tend to be over-confident, so a scalar temperature `T` was fit on the **validation** logits via `scipy.optimize.minimize_scalar` (bounded `(0.05, 10)`):

- **Fitted Temperature:** `T = 0.6212585641187648` (`~0.621`)
- **Validation NLL:** improved from `0.2061` → `0.1543`
- **Baked into export graph:** `Rescaling(1.0 / T)` → `Softmax` (`sugarcane_model.keras` and all `.tflite` files)

Test-set accuracy vs. coverage across confidence thresholds:

| Confidence Threshold | Coverage | Accuracy on Accepted Scans |
| :---: | :---: | :---: |
| `0.50` | 98.82% | 95.54% |
| `0.60` | 97.65% | 96.08% |
| **`0.70` (App Default)** | **95.29%** | **95.99%** |
| `0.80` | 92.65% | 96.51% |
| `0.90` | 86.47% | 96.94% |

Scans with `maxProbability < 0.70` are flagged as **`uncertain`** in the app and prompt the user with a retake bottom sheet containing daylight and framing tips.

### 2.6 TFLite Export & Quantization Benchmarks

Converted via TensorFlow `SavedModel` (`TFLiteConverter.from_saved_model`) with `Optimize.DEFAULT`:

| Variant | File | Test Accuracy (n=340) | Size | Notes |
| :--- | :--- | :---: | :---: | :--- |
| Keras Float32 | `sugarcane_model.keras` | `94.41%` | `58.34 MB` | Reference calibrated Keras model |
| **Float16 (Bundled in App)** | `assets/ml/sugarcane_fp16.tflite` | **`94.71%`** | **`11.86 MB`** | Default mobile model (best accuracy) |
| Dynamic Range | `sugarcane_dynamic.tflite` | `93.82%` | `6.64 MB` | Weight-only quantization |
| Full Integer (INT8) | `sugarcane_int8.tflite` | `91.76%` | `7.17 MB` | Representative dataset (10 batches from `train_ds`) |

---

## 3. Mobile App Features

- **On-Device Leaf Scanner (`ScanScreen`):**
  - Live `camera` preview with a `1:1` square framing guide, torch/flash toggle, gallery picker (`image_picker`), and a collapsible localized *"How to take a clear leaf photo"* 3-step guide.
  - Confident scans (`>= 70%`) auto-save to local history (`shared_preferences` + persisted image under app documents) and open the detailed report; scans `< 70%` display a retake sheet with lighting/framing tips.
- **Explainable AI & Diagnosis Report (`ReportDetailScreen`):**
  - Interactive **4×4 Patch-Occlusion Heatmap** (`computeOcclusionHeatmap`): masks each `56 × 56` px cell with neutral gray `(128, 128, 128)` and overlays normalized confidence-drop intensities over the leaf photo.
  - 5-class probability breakdown, disease/pathogen badges, and pathology cards: **Field Confirmation Check**, **Immediate Actions**, **Bio-Agents & Chemical/Vector Control**, **Antibiotics Warning**, **Next-Season Prevention**, and **KVK & VSI Pune Disclaimer**.
  - **Share Report** via `share_plus` (includes leaf image and structured text summary).
- **Guntha / Acre Dosage Calculator (`DosageCalculatorCard`):**
  - Interactive slider/unit toggle for **Guntha** (`1–80`) and **Acre** (`0.25–10.0`), using `40 Guntha = 1 Acre` and `200 L water / Acre` (`5 L / Guntha`) to calculate exact water volume, `15 L` knapsack pump counts, and disease-specific bio-agent or fungicide/vector spray amounts.
- **Trilingual UI & Voice (`mr`, `hi`, `en`):**
  - First-launch 3-card language picker (`मराठी` / `हिंदी` / `English`) plus persistent AppBar switcher pill.
  - **Text-to-Speech (`flutter_tts`):** *"Listen to Report"* playback button on `ReportDetailScreen` and per-message speaker button on `ChatScreen` mapped to `mr-IN`, `hi-IN`, and `en-IN`.
  - **Speech-to-Text (`speech_to_text`):** Large Mic button in `ChatScreen` for dictating questions in Marathi, Hindi, or English.
- **Hybrid Agronomist Chat (`ChatScreen` & `ChatService`):**
  - Works anytime with or without an attached `DiagnosisResult` banner.
  - Uses **Gemini 2.5 Flash** (`gemini-2.5-flash:generateContent`) when online with a user-configured API key (saved in settings) and strictly replies in the active app language; seamlessly falls back to an offline trilingual pathology/FAQ matcher when offline or unconfigured.
- **Sunlight + Dark Themes (`AppTheme`):**
  - Quick sun/moon AppBar toggle between **High-Contrast Sunlight Light Mode** (for outdoor field glare) and **Dark Slate Mode** (`#0B1120` / `#1E293B` / `#10B981` / `#38BDF8`) with `18sp` readable body typography.

---

## 4. Project Structure

```text
sugarcane_model_bundle/
├── sugarcane-leaf-disease-kaggle.ipynb   # End-to-end Kaggle training, calibration & TFLite export notebook
├── sugarcane_model.keras                 # Calibrated Keras float32 model (58.34 MB)
├── sugarcane_dynamic.tflite              # Dynamic-range quantized TFLite model (6.64 MB)
├── sugarcane_int8.tflite                 # INT8 quantized TFLite model (7.17 MB)
├── l10n.yaml                             # Flutter ARB localization configuration
├── pubspec.yaml                          # Dependencies & asset bundles
├── assets/
│   ├── ml/
│   │   ├── sugarcane_fp16.tflite         # Active FP16 TFLite model (11.86 MB)
│   │   ├── labels.json                   # ["Healthy", "Mosaic", "RedRot", "Rust", "Yellow"]
│   │   └── model_meta.json               # Input shape, temperature T, threshold 0.7
│   └── data/
│       ├── disease_advisory.json         # Base English pathology dataset
│       ├── disease_advisory_en.json      # English MPKV/VSI pathology dataset
│       ├── disease_advisory_hi.json      # Hindi MPKV/VSI pathology dataset
│       └── disease_advisory_mr.json      # Marathi MPKV/VSI pathology dataset
├── lib/
│   ├── main.dart
│   ├── controllers/app_preferences_controller.dart
│   ├── l10n/                             # app_en.arb, app_hi.arb, app_mr.arb & generated localizations
│   ├── models/                           # diagnosis_result.dart, disease_advisory.dart, chat_message.dart
│   ├── services/                         # classifier_service.dart, advisory_service.dart,
│   │                                     # storage_service.dart, chat_service.dart, voice_service.dart
│   ├── screens/                          # language_selection_screen.dart, home_shell.dart, scan_screen.dart,
│   │                                     # report_detail_screen.dart, history_screen.dart, chat_screen.dart
│   ├── theme/app_theme.dart
│   └── widgets/                          # heatmap_overlay.dart, advisory_card.dart,
│                                         # dosage_calculator_card.dart, app_bar_controls.dart
└── android/app/
    ├── build.gradle.kts                  # minSdk = 24, androidResources { noCompress += listOf("tflite") }
    └── src/main/AndroidManifest.xml      # RECORD_AUDIO, INTERNET, TTS/STT <queries>
```

---

## 5. Setup & Running

### Prerequisites
- Flutter SDK (Dart `^3.11.0`)
- Android SDK (`minSdk = 24`)

### Commands

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter run
```

---

## 6. Model Inference Contract

Per [assets/ml/model_meta.json](assets/ml/model_meta.json) and `ClassifierService`:
1. Decode image bytes and apply EXIF orientation (`bakeOrientation`).
2. Center-crop a `1:1` square of size `min(width, height)`.
3. Resize to `224 × 224` (RGB, 3 channels).
4. Pass raw `0.0 – 255.0` `float32` pixel values in shape `[1, 224, 224, 3]` (**do not divide by `255.0` or normalize** — preprocessing and temperature scaling `T = 0.6213` are embedded inside the TFLite graph).
5. Output tensor `[1, 5]` yields calibrated Softmax probabilities corresponding to `["Healthy", "Mosaic", "RedRot", "Rust", "Yellow"]`. Predictions with `maxProbability < 0.70` are treated as `uncertain`.
