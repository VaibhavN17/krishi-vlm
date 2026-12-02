# SUGARCANE LEAF DOCTOR (KRISHI VLM)
## An Offline-First, Trilingual Deep-Learning and Hybrid Agronomist Mobile System for Sugarcane Leaf Disease Diagnosis

---

<p align="center">
  <img src="assets/images/app_icon.png" alt="Sugarcane Leaf Doctor App Icon" width="140" />
</p>

**Document Type:** Comprehensive Technical & Academic Project Report  
**Application Name:** Sugarcane Leaf Doctor (Krishi VLM)  
**Target Platform:** Android (`minSdk = 24`) / Flutter (`Dart ^3.11.0`)  
**Core AI Model:** Temperature-Calibrated `EfficientNetV2B0` (`sugarcane_fp16.tflite`)  
**Supported Languages:** Marathi (`mr`), Hindi (`hi`), English (`en`)  
**Agronomic Alignment:** MPKV Rahuri & VSI Pune Pathology Advisories  
**Repository / Bundle:** `sugarcane_model_bundle` (Release `v1.0.0+1`)  

---

## CERTIFICATE / DECLARATION *(Academic Submission Template)*

> This is to certify that the project report entitled **"Sugarcane Leaf Doctor (Krishi VLM): An Offline-First, Trilingual Deep-Learning and Hybrid Agronomist Mobile System for Sugarcane Leaf Disease Diagnosis"** is a bonafide record of the design, machine-learning experimentation, mobile application engineering, and verification work carried out and documented in the `sugarcane_model_bundle` codebase.
>
> - **Submitted By:** `[Student / Team Name(s)]`  
> - **Roll / Seat Number:** `[Roll Number(s)]`  
> - **Department & Institution:** `[Department Name, College / University Name]`  
> - **Project Guide:** `[Guide Name & Designation]`  
> - **Academic Year:** `2025–2026`  

---

## ABSTRACT

Sugarcane (*Saccharum officinarum*) is one of the highest-value commercial crops in Maharashtra and across India, yet foliar and vascular diseases—particularly **Red Rot**, **Sugarcane Rust**, **Sugarcane Mosaic**, and **Yellow Leaf Disease**—cause severe cane weight decline, ratoon (*khodwa*) failure, and loss of sugar recovery when undetected in early field stages. Rural farmers frequently lack immediate access to plant pathologists, struggle with English-only software interfaces, and operate in agricultural belts with unreliable or absent cellular Internet connectivity. Furthermore, inappropriate field advice often leads farmers to spray agricultural antibiotics against fungal or viral pathogens, inflating input costs without therapeutic benefit.

This report presents **Sugarcane Leaf Doctor (Krishi VLM)**, an end-to-end, offline-first mobile decision-support system combining on-device computer vision, explainable artificial intelligence (XAI), trilingual voice interaction, localized agronomic calculators, and local-first relational data synchronization. On the machine learning side, a two-stage transfer-learning classifier built upon **EfficientNetV2B0** (ImageNet-pretrained, `224 × 224` RGB input) was trained in TensorFlow `2.21.0` and Keras `3.13.2` on Kaggle dual GPUs using a deduplicated, leakage-free **GroupShuffleSplit** derived from the 5-class **Daphal & Koli** sugarcane leaf disease dataset (`2,521` raw images → `2,311` MD5-unique files → `2,253` perceptual `dhash` leaf clusters → `1,622` train / `349` validation / `340` test).

The float reference model achieved **94.41% overall accuracy** (`0.9432` macro F1-score) on the `340` unseen test leaves. Post-hoc **temperature scaling** (`T = 0.6212585641187648`) reduced validation negative log-likelihood from `0.2061` to `0.1543`, enabling reliable confidence gating at a **70% (`0.70`) threshold** (`95.29%` coverage at `95.99%` accepted accuracy) that prompts farmers to retake blurry or poorly framed photos. Converting the calibrated graph via `SavedModel` to **TensorFlow Lite Float16 (`sugarcane_fp16.tflite`)** compressed the model by **79.7%** (from `58.34 MB` to `11.86 MB`) while improving test accuracy to **94.71%**.

On the mobile engineering side, the Flutter application implements a complete user lifecycle (**Language Selection → Offline-First Farmer Registration/Login → 5-Section Shell: Home, Scan, Reports, Agri-Chat, Profile**). All diagnostic reports carry an interactive **4×4 patch-occlusion XAI focus heatmap**, **Marathi/Hindi/English** Text-to-Speech and Speech-to-Text voice assistance, a **Guntha/Acre spray dosage calculator** (`40 Guntha = 1 Acre`, `200 L water/Acre`), and **MPKV Rahuri / VSI Pune** pathology guidance (including explicit warnings against antibiotics). **Agri-Chat** supports direct in-chat leaf scanning and photo uploads, maintains farmer land and conversation context, uses admin-configured multimodal **Gemini 2.5 Flash** when Internet connectivity is available, provides honest offline connectivity notices when disconnected, and persists all user profiles, scan reports, and chat records first in local **SQLite** before synchronizing automatically to the backend database when Internet access is restored.

---

## TABLE OF CONTENTS

1. [Chapter 1: Introduction](#chapter-1-introduction)
2. [Chapter 2: Literature Survey & Agronomic Domain Context](#chapter-2-literature-survey--agronomic-domain-context)
3. [Chapter 3: System Requirements & Feasibility Study](#chapter-3-system-requirements--feasibility-study)
4. [Chapter 4: Dataset Curation, Deduplication & Preprocessing](#chapter-4-dataset-curation-deduplication--preprocessing)
5. [Chapter 5: Deep Learning Architecture, Training & Calibration](#chapter-5-deep-learning-architecture-training--calibration)
6. [Chapter 6: Experimental Results, Confusion Matrix & Explainable AI](#chapter-6-experimental-results-confusion-matrix--explainable-ai)
7. [Chapter 7: System Architecture & Mobile Application Engineering](#chapter-7-system-architecture--mobile-application-engineering)
8. [Chapter 8: Testing, Verification & Release Engineering](#chapter-8-testing-verification--release-engineering)
9. [Chapter 9: Mobile Application Outputs & Screenshots](#chapter-9-mobile-application-outputs--screenshots)
10. [Chapter 10: Conclusion & Future Scope](#chapter-10-conclusion--future-scope)
11. [References](#references)
12. [Appendices (A, B, C)](#appendices)

---

## LIST OF FIGURES

| Figure | Description | Source File |
| :---: | :--- | :--- |
| Figure 1.1 | Sugarcane Leaf Doctor Application Icon | [app_icon.png](assets/images/app_icon.png) |
| Figure 4.1 | Raw Class Distribution, Deduplication Funnel & Leakage-Free Split | [dataset_distribution_and_split.png](docs/images/dataset_distribution_and_split.png) |
| Figure 4.2 | Sample Augmented Training Batch (`224 × 224` RGB) | [notebook_cell_06_fig_0.png](docs/images/notebook_cell_06_fig_0.png) |
| Figure 5.1 | Two-Stage EfficientNetV2B0 Model & Calibration Architecture | Mermaid Diagram (Chapter 5) |
| Figure 5.2 | Two-Stage Training & Validation Accuracy and Loss Curves (28 Epochs) | [training_curves_stage1_stage2.png](docs/images/training_curves_stage1_stage2.png) |
| Figure 5.3 | Temperature-Scaled Confidence Threshold vs. Coverage & Accuracy | [confidence_calibration_curve.png](docs/images/confidence_calibration_curve.png) |
| Figure 5.4 | Model Artifact Size vs. Test Accuracy Across Export Variants | [tflite_quantization_benchmark.png](docs/images/tflite_quantization_benchmark.png) |
| Figure 6.1 | Unseen Test Set Per-Class Precision, Recall & F1-Score (`n = 340`) | [per_class_metrics.png](docs/images/per_class_metrics.png) |
| Figure 6.2 | Unseen Test Set Confusion Matrix (`n = 340`) | [notebook_cell_09_fig_1.png](docs/images/notebook_cell_09_fig_1.png) |
| Figure 7.1 | End-to-End Application Workflow & 5-Section Navigation Shell | Mermaid Diagram (Chapter 7) |
| Figure 7.2 | Local-First SQLite Storage & Conditional Database Sync Sequence | Mermaid Diagram (Chapter 7) |
| Figures 9.1–9.11 | Verified Mobile Application Output Screenshots (English & Marathi) | `docs/images/mobile_outputs/` |

---

## LIST OF TABLES

| Table | Description |
| :---: | :--- |
| Table 2.1 | Comparative Analysis of Lightweight CNN Backbones Considered for Edge Deployment |
| Table 2.2 | Pathology Profiles of the 5 Sugarcane Leaf Classes (MPKV Rahuri & VSI Pune Alignment) |
| Table 3.1 | Functional Requirements Specification (FR-01 to FR-12) |
| Table 3.2 | Non-Functional Requirements & Quality Targets |
| Table 3.3 | Training & Mobile Runtime Hardware/Software Stack |
| Table 4.1 | Raw Dataset Class Counts and Leakage-Free Split Summary |
| Table 4.2 | Training Data Augmentation Transformations (`aug` Sequential Pipeline) |
| Table 5.1 | Stage 1 Head Training Epoch-by-Epoch Metrics (Epochs 1–8) |
| Table 5.2 | Stage 2 Fine-Tuning Epoch-by-Epoch Metrics (Epochs 1–20) |
| Table 5.3 | Temperature-Scaled Confidence Threshold Evaluation (`T = 0.621`) |
| Table 5.4 | Exported Model Variants & TFLite Quantization Benchmarks (`n = 340`) |
| Table 6.1 | Unseen Test Set Classification Report (`n = 340`, Keras Float Reference) |
| Table 6.2 | Numerical Confusion Matrix on Test Set (`n = 340`) |
| Table 6.3 | Per-Class True Positives, False Positives, False Negatives & Specificity |
| Table 7.1 | Five-Section Application Navigation Responsibilities |
| Table 7.2 | Disease-Specific Guntha / Acre Spray Formulas (`40 Guntha = 1 Acre`, `200 L / Acre`) |
| Table 7.3 | Local SQLite Database Schema (`sugarcane_doctor.db`, Version 2) |
| Table 8.1 | Automated Verification Summary (`gen-l10n`, `flutter analyze`, `flutter test`) |
| Table 8.2 | Archived Android Release APK Artifacts (`releases/v1.0.0/`) |

---

<div style="page-break-after: always;"></div>

## CHAPTER 1: INTRODUCTION

### 1.1 Background and Agricultural Motivation

Sugarcane (*Saccharum officinarum*) forms the backbone of rural agro-industrial economies across India, particularly in Maharashtra, Uttar Pradesh, and Karnataka, supplying raw material for sugar mills, jaggery units, cogeneration plants, and ethanol distilleries. Because sugarcane is a long-duration crop (12–18 months for *Suru*, *Pre-seasonal*, and *Adsali* plantings, often followed by 1–2 *ratoon* or **खोडवा / khodwa** cycles), foliar and systemic diseases accumulate rapidly across seasons if infected planting material (*setts*) or vector insects go unmanaged.

Four diseases disproportionately threaten field productivity:
1. **Red Rot** (*Colletotrichum falcatum*), widely known as the *"cancer of sugarcane"*, rots internal stalk pith, ferments sucrose, and can cause total crop collapse in susceptible cultivars such as `CoC 671`.
2. **Sugarcane Rust** (*Puccinia melanocephala* and *Puccinia kuehnii*) erupts during cool-humid and monsoon periods, covering leaf undersides with powdery pustules that prematurely scorch photosynthetic foliage.
3. **Sugarcane Mosaic** (*Sugarcane mosaic virus*, SCMV / *Sorghum mosaic virus*, SrMV) spreads via infected setts and aphid vectors, causing mottled chlorotic streaks and stunting shoots.
4. **Yellow Leaf Disease** (*Sugarcane yellow leaf virus*, SCYLV) invades phloem tissue, turning abaxial midribs intense canary-yellow and severely depressing ratoon yields.

Despite high smartphone penetration among farmers and village extension workers, practical digital field diagnostics remain limited by four systemic barriers:
- **Connectivity Dead Zones:** Agricultural fields often lack stable 4G/5G connectivity, causing cloud-only AI classifiers and web portals to fail at the point of need.
- **Language & Literacy Barriers:** Most plant-pathology resources are published in technical English rather than **Marathi (`मराठी`)** or **Hindi (`हिंदी`)** with spoken audio support.
- **Black-Box Opacity & Over-Confidence:** Standard softmax classifiers output confident guesses even on blurry, shadowed, or off-target photos, eroding farmer trust.
- **Actionability Gap:** Knowing a disease name alone is insufficient—farmers need local field-confirmation checks (e.g., splitting a stalk for Red Rot white cross-bands), exact **Guntha/Acre** water and spray quantities, biological agent options, and explicit warnings against spraying ineffective **antibiotics**.

### 1.2 Problem Statement

To design, train, calibrate, verify, and deploy an **offline-first, trilingual mobile diagnostic and agronomic advisory platform** (`Sugarcane Leaf Doctor`) that:
1. Classifies sugarcane leaves across five categories (`Healthy`, `Mosaic`, `RedRot`, `Rust`, `Yellow`) completely on-device using a compact, leakage-free, temperature-calibrated deep learning model.
2. Explains model predictions visually using **4×4 patch-occlusion sensitivity heatmaps** and guards against unreliable captures via a calibrated `0.70` confidence threshold.
3. Delivers localized, voice-enabled pathology advisories and interactive **Guntha/Acre** dosage calculations aligned with **MPKV Rahuri** and **VSI Pune** standards.
4. Implements a structured end-to-end mobile workflow—covering language selection, offline-first farmer authentication and land profiling, organized Home/Scan/Reports/Agri-Chat/Profile sections, multimodal in-chat leaf scanning, honest offline connectivity handling, and local-first SQLite storage with automatic cloud database synchronization.

### 1.3 Objectives of the Proposed System

- **Objective 1 — Leakage-Free ML Pipeline:** Eliminate exact byte duplicates and perceptual near-duplicates before train/validation/test splitting so evaluation metrics reflect true generalization on unseen leaves.
- **Objective 2 — Calibrated Edge Inference:** Apply temperature scaling and FP16 TensorFlow Lite quantization to achieve high accuracy (`> 94%`) within a compact mobile footprint (`< 12 MB`).
- **Objective 3 — Explainable & Safe Field Screening:** Provide on-device 4×4 occlusion heatmaps, physical confirmation steps, and explicit warnings that antibiotics do not cure fungal or viral sugarcane diseases.
- **Objective 4 — Multilingual & Voice-Accessible UX:** Deliver native Marathi, Hindi, and English interfaces with Text-to-Speech (`flutter_tts`), Speech-to-Text (`speech_to_text`), and high-contrast Sunlight Light & Dark Slate themes.
- **Objective 5 — Offline-First Data & Hybrid Chat Workflow:** Store farmer accounts, land details, scan reports, and chat conversations (including scanned leaf photos) locally in SQLite first, synchronizing automatically to an admin-configured database when Internet access is available, while ensuring Agri-Chat clearly separates user and agent messages and reports connectivity unavailability honestly rather than fabricating hardcoded answers.

### 1.4 Scope and Limitations

- **Supported Crop & Classes:** Trained specifically on 5 sugarcane leaf classes (`Healthy`, `Mosaic`, `RedRot`, `Rust`, `Yellow`). Non-sugarcane plants or unrelated nutrient deficiencies outside these classes may trigger `uncertain` (`< 70%`) warnings or require visual confirmation.
- **Advisory Scope:** Screening tool intended to assist field scouting alongside **Krishi Vigyan Kendra (KVK)**, **MPKV Rahuri**, and **VSI Pune** extension officers; does not replace laboratory PCR/histopathology confirmation.
- **Cloud Services:** Live conversational **Agri-Chat** (Gemini 2.5 Flash) and remote database synchronization require Internet connectivity and admin-configured build/code credentials (`AppConfig`); all scanning, XAI heatmaps, saved reports, dosage calculation, TTS voice, and local SQLite persistence operate 100% offline.

### 1.5 Organization of the Report

- **Chapter 2** reviews related work in mobile crop pathology, lightweight CNN backbones, explainable AI, and MPKV/VSI agronomic guidelines.
- **Chapter 3** specifies functional/non-functional requirements, runtime environments, and feasibility.
- **Chapter 4** details dataset curation, MD5 deduplication, perceptual `dhash` clustering, `GroupShuffleSplit`, and augmentation.
- **Chapter 5** covers the `EfficientNetV2B0` two-stage training architecture, epoch-by-epoch logs, temperature calibration, and TFLite quantization.
- **Chapter 6** analyzes test-set precision/recall/F1, the confusion matrix, misclassification patterns, and 4×4 occlusion XAI.
- **Chapter 7** describes the Flutter mobile architecture, authentication, 5-section navigation, Agri-Chat design, SQLite schema, sync engine, and release build automation.
- **Chapter 8** documents static analysis, automated unit/widget tests, and release APK verification.
- **Chapter 9** provides the dedicated mobile output gallery template for device screenshots.
- **Chapter 10** summarizes findings and future enhancements, followed by References and Appendices.

---

<div style="page-break-after: always;"></div>

## CHAPTER 2: LITERATURE SURVEY & AGRONOMIC DOMAIN CONTEXT

### 2.1 Evolution of Plant Leaf Disease Detection

Automated plant pathology screening has evolved across three primary paradigms:
1. **Classical Image Processing & Handcrafted Features:** Early approaches extracted color histograms (HSV/LAB), texture descriptors (GLCM, LBP), and lesion-shape features paired with SVMs or Random Forests. While interpretable, these pipelines broke down under field variations in solar glare, soil backgrounds, and leaf orientation.
2. **Server-Hosted Deep Convolutional Neural Networks:** Cloud-deployed ResNet, VGG, or Inception models improved classification accuracy dramatically on benchmark datasets such as PlantVillage and crop-specific corpora, including the Daphal & Koli sugarcane leaf dataset. However, cloud-only inference fails in rural farms without reliable cellular bandwidth and incurs recurring server latency and API costs.
3. **Edge-Quantized Transfer Learning with Explainable AI:** Modern mobile frameworks (`TensorFlow Lite` / `LiteRT`) enable sub-second on-device CNN inference via depthwise separable convolutions, inverted residual blocks, and FP16/INT8 quantization. Combining calibrated mobile CNNs with post-hoc visual attribution (such as patch occlusion) bridges accuracy, offline availability, and farmer trust.

### 2.2 Comparative Analysis of Lightweight CNN Backbones

The training pipeline (`sugarcane-leaf-disease-kaggle.ipynb`) supports lightweight mobile-friendly ImageNet backbones (`EfficientNetV2B0` and `MobileNetV3Large`). Table 2.1 compares architectural trade-offs considered for smartphone deployment.

| Backbone | Key Architectural Mechanisms | Built-in Preprocessing | Strength for Sugarcane Leaves | Trade-off |
| :--- | :--- | :---: | :--- | :--- |
| **EfficientNetV2B0** *(Selected)* | Fused-MBConv + MBConv blocks, compound scaling, Squeeze-and-Excitation | Yes (`include_preprocessing=True`, accepts `0–255` RGB) | Superior fine-grained texture sensitivity for small rust pustules & mosaic mottling | Slightly larger FP16 file (`11.86 MB`) than MobileNetV3 |
| **MobileNetV3Large** | Depthwise separable convolutions, Hard-Swish, SE blocks | Yes (`include_preprocessing=True`) | Very fast CPU latency and compact footprint | Slightly lower fine-grained accuracy under field clutter |
| **ResNet50 / VGG16** *(Not selected)* | Heavy standard `3×3` residual / dense layers | Separate normalization | Strong desktop baseline | Excessively large (`> 90–500 MB`) and slow on budget Android phones |

### 2.3 Explainable AI (XAI) for Field Verification

Deep neural networks can occasionally latch onto background soil, sky, or shadow edges rather than actual foliar lesions. While gradient-based methods like Grad-CAM require exposing intermediate feature-map tensors inside the exported TFLite graph (complicating quantization and mobile memory usage), **Model-Agnostic Patch-Occlusion Sensitivity Mapping** operates purely via standard black-box forward passes on the deployed `sugarcane_fp16.tflite` interpreter:
- By dividing the `224 × 224` input into a `4 × 4` grid of `56 × 56` px patches and masking each patch with neutral gray `(128, 128, 128)`, the drop in predicted class probability directly quantifies how strongly each spatial region drives the model's decision.
- Farmers can toggle **"Show AI Focus Heatmap"** on `ReportDetailScreen` to verify that high-importance cells align with actual midrib lesions, mosaic streaks, or rust pustules.

### 2.4 Agronomic Context: MPKV Rahuri & VSI Pune Alignment

All offline and AI-assisted recommendations in `assets/data/disease_advisory_*.json` (`en`, `hi`, `mr`) are structured around recommendations from **Mahatma Phule Krishi Vidyapeeth (MPKV), Rahuri** and **Vasantdada Sugar Institute (VSI), Pune**. Table 2.2 summarizes the five diagnostic classes.

| Class | Display Name | Causal Pathogen | Pathogen Type | Key Visual & Field Confirmation | Recommended Control & Safeguards |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `Healthy` | Healthy Leaf | None | None | Deep green blade; inspect leaves 3–6 and lower nodes to rule out hidden pests | Balanced NPK, clean bunds, ratoon trash mulching + *Trichoderma viride*, 50–52°C nursery sett treatment |
| `Mosaic` | Sugarcane Mosaic | *Sugarcane mosaic virus* (SCMV) / *Sorghum mosaic virus* (SrMV) | Virus | Light/dark green mottling islands on young whorl leaves held against sunlight | Rogue infected clumps, sanitize knives (10% bleach), control aphids (Imidacloprid `0.5 mL/L` or Thiamethoxam `0.3 g/L`); **no antibiotics** |
| `RedRot` | Red Rot | *Colletotrichum falcatum* (*Glomerella tucumanensis*) | Fungus | Reddish upper midrib lesions; **split stalk lengthwise** for dull red pith with white cross-bands & sour alcoholic smell | Rogue & burn clumps, stop water runoff, **do not ratoon**, replace `CoC 671` with `Co 86032` / `CoM 0265`, *Trichoderma viride* + *Pseudomonas fluorescens*; **no antibiotics** |
| `Rust` | Sugarcane Rust | *Puccinia melanocephala* / *Puccinia kuehnii* | Fungus | Elongated raised pustules on underside; **rub underside** for rusty-brown/orange spore powder | Improve drainage, avoid excess N, spray *Pseudomonas fluorescens* (`5 g/L`) or Azoxystrobin + Difenoconazole (`1 mL/L`) / Propiconazole (`1 mL/L`) / Mancozeb (`2.5 g/L`); **no antibiotics** |
| `Yellow` | Yellow Leaf Disease | *Sugarcane yellow leaf virus* (SCYLV, Polerovirus) | Virus | Intense canary-yellow **abaxial midrib** on leaves 3–6 while blade stays green | Use clean tissue-culture/50–52°C setts, control sugarcane aphid (*Melanaphis sacchari*), avoid heavy ratoon; **no antibiotics** |

### 2.5 Detailed Pathology & Field Management Profiles

Each localized advisory entry (`assets/data/disease_advisory_en.json`, `disease_advisory_hi.json`, `disease_advisory_mr.json`) structures field actionability into six standardized sections:

1. **Red Rot (`Colletotrichum falcatum` — Critical Severity):**
   - *Diagnostic Markers:* Reddish lesions along upper leaf midribs; yellowing and withering of the 3rd and 4th leaves; shrunken dark rind on drying stalks.
   - *Mandatory Field Confirmation:* Split an affected cane stalk lengthwise with a clean knife—Red Rot reveals dull red internal pith interrupted by distinct horizontal **white cross-bands** and emits a sour alcoholic odor.
   - *Management Protocol:* Immediately rogue and burn or deeply bury infected clumps with roots; halt irrigation outflow from affected plots; sterilize cane knives using `10%` bleach, `70%` alcohol, or flame; **never keep a ratoon (`khodwa`) crop** in an affected field; replace susceptible `CoC 671` with resistant/tolerant `Co 86032` or `CoM 0265`; rotate infected fields with flooded paddy (rice) for `1–2` seasons.
   - *Biological & Sett Protection:* Pre-plant sett dip (`15–20` minutes) in *Trichoderma viride* (`10 g/L`), *Pseudomonas fluorescens* (`10 g/L`), or `Azoxystrobin + Difenoconazole` (`1 mL/L`) / `Carbendazim 50% WP` (`2 g/L`) / `Propiconazole 25% EC` (`1 mL/L`); soil enrichment with *Trichoderma viride* at `2.5 kg/ha` (`1 kg/Acre`) mixed with FYM/compost.

2. **Sugarcane Rust (`Puccinia melanocephala` / `Puccinia kuehnii` — Moderate Severity):**
   - *Diagnostic Markers:* Chlorotic flecks turning rusty brown or orange; elongated raised pustules on leaf undersides; premature tip/margin drying.
   - *Mandatory Field Confirmation:* Rub the leaf underside against white paper or a finger to verify visible powdery spore dust.
   - *Management Protocol:* Improve drainage and canopy airflow; avoid excess nitrogen top-dressing during cool-humid weather; spray *Pseudomonas fluorescens* (`5 g/L`) at early fleck stage or `Azoxystrobin + Difenoconazole` (`1 mL/L`) / `Propiconazole 25% EC` (`1 mL/L`) / `Mancozeb 75% WP` (`2.5 g/L`), repeating after `14–15` days with mode-of-action rotation if humidity persists.

3. **Sugarcane Mosaic (`SCMV` / `SrMV` — Moderate to High Severity):**
   - *Diagnostic Markers:* Contrasting light-green and dark-green islands/streaks parallel to veins on young whorl leaves; shoot stunting.
   - *Mandatory Field Confirmation:* Hold youngest unfurled whorl leaves against daylight to distinguish mosaic islands from uniform chlorosis.
   - *Management Protocol:* No chemical virucide cures infected clumps. Rogue early; sterilize knives with `10%` bleach; remove grass weed hosts (maize, sorghum, Johnson grass) on bunds; suppress aphid vectors (*Rhopalosiphum maidis*, *Melanaphis sacchari*) with `Imidacloprid 17.8% SL` (`0.5 mL/L`) or `Thiamethoxam 25% WG` (`0.3 g/L`); avoid ratooning if incidence exceeds `10–15%`.

4. **Yellow Leaf Disease (`SCYLV`, Polerovirus — High Severity):**
   - *Diagnostic Markers:* Bright canary-yellow abaxial midrib on leaves `3–6` while leaf lamina stays green; later tip necrosis and pinkish-red tinting on aging midribs.
   - *Mandatory Field Confirmation:* Inspect the underside of midribs on leaves `3–6` from the top whorl to differentiate SCYLV from uniform nitrogen deficiency.
   - *Management Protocol:* Use virus-indexed meristem tissue-culture seed or `50–52°C` hot-water/aerated-steam nursery setts (`2` hours); monitor and manage sugarcane aphids; preserve natural ladybird beetle predators; avoid consecutive ratooning in heavily infected blocks.

5. **Healthy Leaf & Universal Antibiotics Safeguard:**
   - Every advisory card explicitly warns farmers **not to spray agricultural antibiotics** (such as streptomycin or tetracycline), as antibiotics have zero therapeutic efficacy against fungal or viral sugarcane pathogens and waste farm capital.

---

<div style="page-break-after: always;"></div>

## CHAPTER 3: SYSTEM REQUIREMENTS & FEASIBILITY STUDY

### 3.1 Functional Requirements

| ID | Requirement | Module / File | Priority |
| :---: | :--- | :--- | :---: |
| **FR-01** | First-launch trilingual language selector (`मराठी`, `हिंदी`, `English`) with instant preview & persistent AppBar switcher | `LanguageSelectionScreen`, `AppPreferencesController` | High |
| **FR-02** | Offline-first farmer registration & login using salted SHA-256 credentials and persistent session | `AuthScreen`, `AuthService`, `LocalDatabaseService` | High |
| **FR-03** | Organized 5-section main shell (**Home**, **Scan**, **Reports**, **Agri-Chat**, **Profile**) | `HomeShell`, `HomeScreen` | High |
| **FR-04** | Live camera `1:1` square leaf scanner with torch/flash toggle, collapsible 3-step photo tips, and gallery picker | `ScanScreen`, `ClassifierService` | High |
| **FR-05** | Temperature-calibrated confidence gating (`>= 0.70` saves automatically; `< 0.70` prompts retake sheet with option to inspect without saving) | `DiagnosisResult`, `ScanScreen` | High |
| **FR-06** | Detailed Diagnosis Report with 4×4 patch-occlusion XAI heatmap toggle, 5-class probability bars, pathology cards, and share export | `ReportDetailScreen`, `HeatmapOverlay`, `AdvisoryCard` | High |
| **FR-07** | Interactive Guntha / Acre spray volume & chemical/bio-agent dosage calculator (`40 Guntha = 1 Acre`, `200 L/Acre`, `15 L` pumps) | `DosageCalculatorCard` | High |
| **FR-08** | Trilingual voice output (TTS `Listen to Report` & per-message chat speaker) and voice dictation (STT Mic in `mr-IN`, `hi-IN`, `en-IN`) | `VoiceService` | Medium |
| **FR-09** | Saved Reports timeline scoped per logged-in user with disease filter chips, sync badges, delete support, and farmer/land storage summary | `HistoryScreen` | High |
| **FR-10** | Agri-Chat supporting camera/gallery leaf photo scanning in chat, user vs. agent visual separation, conversation & land context, admin-configured Gemini AI online, and honest offline connectivity notice | `ChatScreen`, `ChatService`, `AppConfig` | High |
| **FR-11** | Farmer & land details editor (acres/Guntha, village, variety, soil, irrigation, planting stage) + data storage transparency & manual/auto sync | `ProfileScreen`, `RemoteSyncService` | High |
| **FR-12** | Automatic Gradle APK archiving per version (`releases/v<version>/`) with SHA-256 checksums and standalone `model/` shareable bundle | `android/app/build.gradle.kts`, `scripts/build_release.ps1` | Medium |

### 3.2 Non-Functional Requirements

| Category | Specification |
| :--- | :--- |
| **Offline Availability** | 100% of core workflows (auth, camera/gallery scanning, TFLite inference, 4×4 heatmap, dosage calculator, TTS, local SQLite reports & chat persistence) function without Internet connectivity. |
| **Field Readability** | High-contrast **Sunlight Light Mode** (`#F1F5F9` / `#FFFFFF` / `#047857`) and **Dark Slate Mode** (`#0B1120` / `#1E293B` / `#10B981`) with `18sp` body typography (`AppTheme`). |
| **Security & Admin Control** | Passwords hashed with 16-byte CSPRNG salt + SHA-256 (`crypto`). AI API keys and remote database endpoints are strictly admin-configured in `AppConfig` (compile-time `--dart-define` or code constants) and never exposed in user UI. |
| **Data Integrity** | Local-first write pattern: every scan, profile edit, and chat message is persisted in SQLite (`sync_status = 'pending'`) before any network call is attempted. |
| **Model Footprint** | Active mobile TFLite asset `sugarcane_fp16.tflite` is `11.86 MB` (`11,862,132` bytes), uncompressed inside APK (`noCompress += listOf("tflite")`). |

### 3.3 Hardware and Software Specifications

| Layer | Specification Used in This Project |
| :--- | :--- |
| **ML Training Environment** | Kaggle Dual-GPU (`GPU:0`, `GPU:1`), Python `3.13`, TensorFlow `2.21.0`, Keras `3.13.2`, `scikit-learn`, `scipy`, `Pillow`, `matplotlib`, `numpy` |
| **Mobile Framework** | Flutter SDK (Dart `^3.11.0`), Material 3 (`useMaterial3: true`), `flutter_localizations` + `intl ^0.20.2` |
| **Key Flutter Dependencies** | `tflite_flutter ^0.12.1`, `image ^4.3.0`, `camera ^0.11.0+2`, `image_picker ^1.1.2`, `sqflite ^2.4.2+1`, `shared_preferences ^2.3.2`, `path_provider ^2.1.4`, `http ^1.2.2`, `crypto ^3.0.8`, `flutter_tts ^4.2.0`, `speech_to_text ^7.0.0`, `share_plus ^10.1.2` |
| **Target Android SDK** | `minSdk = 24` (Android 7.0 Nougat+), `compileSdk` / `targetSdk` via Flutter Gradle Plugin, AGP `8.11.1`, Kotlin `2.2.20`, Java `17` |

### 3.4 Feasibility Study

- **Technical Feasibility:** Proven through working Kaggle TFLite export (`94.71%` FP16 accuracy) and verified Flutter widget/unit tests plus split-ABI release APK builds (`34.77–42.14 MB` per ABI).
- **Operational Feasibility:** Designed specifically for Indian sugarcane growers via Marathi/Hindi/English UI, voice readout, Guntha/Acre units, and zero technical configuration required from the farmer.
- **Economic Feasibility:** On-device TFLite screening eliminates cloud GPU inference costs per scan; admin-configured hybrid chat and sync minimize bandwidth usage.

---

<div style="page-break-after: always;"></div>

## CHAPTER 4: DATASET CURATION, DEDUPLICATION & PREPROCESSING

### 4.1 Source Dataset Profile

The machine learning pipeline uses the publicly available **Sugarcane Leaf Disease Dataset** (`nirmalsankalana/sugarcane-leaf-disease-dataset`, originally curated by Daphal & Koli) containing **2,521 raw leaf images** distributed evenly across **5 classes**:

| Class Index | Label (`labels.json`) | Raw Image Count | Share of Raw Dataset |
| :---: | :--- | :---: | :---: |
| `0` | `Healthy` | 522 | 20.71% |
| `1` | `Mosaic` | 462 | 18.33% |
| `2` | `RedRot` | 518 | 20.55% |
| `3` | `Rust` | 514 | 20.39% |
| `4` | `Yellow` | 505 | 20.03% |
| **Total** | **5 Classes** | **2,521** | **100.00%** |

![Dataset Distribution and Leakage-Free Split](docs/images/dataset_distribution_and_split.png)  
*Figure 4.1: Raw class counts (`n = 2,521`) and progressive deduplication / `GroupShuffleSplit` pipeline (`1,622` Train / `349` Val / `340` Test).*

### 4.2 Exact Byte-Level Deduplication (MD5)

Public agricultural image datasets frequently contain identical files copied across augmentation folders or class directories. Before splitting, the notebook computes the **MD5 cryptographic hash** of every file's raw bytes (`hashlib.md5(Path(p).read_bytes()).hexdigest()`):
- **Raw images scanned:** `2,521`
- **Exact byte-identical duplicates removed:** `210`
- **Unique image files retained:** `2,311`

### 4.3 Near-Duplicate Clustering via Perceptual Difference Hashing (`dhash`)

Removing exact MD5 duplicates alone does not prevent **data leakage**: cropped, rotated, or slightly brightness-adjusted variants of the *same physical leaf* have different MD5 hashes yet appear visually identical. Splitting those randomly across training and test sets artificially inflates validation/test accuracy.

To prevent cross-split leakage, the pipeline implements `compute_dhash(img_path, hash_size=8)`:
1. Opens each image and converts it to 8-bit grayscale (`"L"`).
2. Resizes to `(hash_size + 1) × hash_size` = **`9 × 8`** using `Image.Resampling.LANCZOS`.
3. Computes horizontal intensity gradients (`pixels[:, 1:] > pixels[:, :-1]`), producing a **64-bit binary fingerprint** per image.
4. Clusters images greedily using **Hamming distance ≤ 6** (`dists <= 6`).

Result of perceptual clustering:
- **`2,311` unique image files** grouped into **`2,253` unique physical leaf clusters**.

### 4.4 Leakage-Free Group-Aware Splitting (`GroupShuffleSplit`)

Using `sklearn.model_selection.GroupShuffleSplit` (`SEED = 42`) keyed on the `2,253` `dhash` group IDs guarantees that all near-duplicate shots of the same leaf land exclusively in one split:

| Split | Proportion | Image Count | Purpose |
| :--- | :---: | :---: | :--- |
| **Training (`train_ds`)** | ~70% | **1,622** | Stage 1 head training, Stage 2 fine-tuning, INT8 representative calibration |
| **Validation (`val_ds`)** | ~15% | **349** | `EarlyStopping`, `ReduceLROnPlateau`, Temperature `T` optimization |
| **Test (`test_ds`)** | ~15% | **340** | Final held-out evaluation, Confusion Matrix, TFLite quantization benchmark |
| **Total Deduplicated** | **100%** | **2,311** | Zero cross-split leaf leakage |

### 4.5 Input Preprocessing Contract & Data Augmentation

To guarantee exact **training–inference parity** between Kaggle TensorFlow and the Flutter `ClassifierService`:
1. **Image Decoding & EXIF Orientation:** On mobile (`ClassifierService._preprocessToFloat32Buffer`), raw bytes are decoded and rotated per EXIF tags (`img.bakeOrientation`).
2. **Center Square Crop (`1:1`):** `cropSize = min(width, height)` centered at `((width - cropSize) ~/ 2, (height - cropSize) ~/ 2)`.
3. **Resize to `224 × 224`:** Bilinear resizing to `(224, 224)` RGB (`3` channels).
4. **Raw `0.0 – 255.0` Float32 Range:** Pixel values are passed unscaled (`0.0–255.0`) because `EfficientNetV2B0(..., include_preprocessing=True)` embeds ImageNet scaling directly inside the model graph.

During training (`train_ds` only, `BATCH = 32`), the following stochastic augmentations are applied (`Table 4.2`):

| Augmentation Layer | Parameter | Purpose |
| :--- | :--- | :--- |
| `RandomFlip` | `"horizontal_and_vertical"` | Orientation invariance for field handheld shots |
| `RandomRotation` | `0.15` | Robustness to tilted leaf angles |
| `RandomZoom` | `0.15` | Distance variations (`15–25 cm` camera spacing) |
| `RandomTranslation` | `(0.08, 0.08)` | Off-center leaf framing tolerance |
| `RandomContrast` | `0.10` | Cloud cover vs. harsh sunlight variation |
| `RandomBrightness` | `0.10`, `value_range=(0, 255)` | Exposure differences across smartphone sensors |

![Augmented Training Samples](docs/images/notebook_cell_06_fig_0.png)  
*Figure 4.2: Sample augmented `224 × 224` RGB training batch rendered in Kaggle Notebook Cell 06 (`RedRot`, `Mosaic`, `Yellow`, `Healthy`).*

---
<div style="page-break-after: always;"></div>

## CHAPTER 5: DEEP LEARNING ARCHITECTURE, TRAINING & CALIBRATION

### 5.1 Transfer Learning Architecture

The classifier leverages **EfficientNetV2B0** pretrained on ImageNet as a feature extractor (`include_top=False`, `include_preprocessing=True`) coupled with a compact regularization head emitting unnormalized logits, followed by post-hoc temperature scaling and softmax exported into the final deployment graph:

```mermaid
flowchart LR
    A["Input Image\n(None, 224, 224, 3)\nfloat32 [0.0..255.0]"] --> B["EfficientNetV2B0 Backbone\n(include_preprocessing=True,\nImageNet weights)"]
    B --> C["GlobalAveragePooling2D"]
    C --> D["Dropout (rate = 0.30)"]
    D --> E["Dense (units = 5, name='logits')"]
    E --> F["Rescaling (1.0 / T)\nT = 0.6212585641"]
    F --> G["Softmax (name='probs')\n5 Calibrated Probabilities"]
```
*Figure 5.1: End-to-end EfficientNetV2B0 inference graph with embedded preprocessing and temperature scaling.*

- **Loss Function:** `CategoricalCrossentropy(from_logits=True, label_smoothing=0.1)` — label smoothing discourages extreme logit magnitudes and improves generalization across visually overlapping chlorosis symptoms.

### 5.2 Two-Stage Training Strategy

To preserve pretrained ImageNet edge/texture filters while adapting upper semantic layers to sugarcane leaf lesions, training executes in two consecutive stages:

1. **Stage 1 — Classification Head Warm-Up (8 Epochs):**
   - `base.trainable = False` (only `GlobalAveragePooling2D → Dropout(0.3) → Dense(5)` updates).
   - Optimizer: `Adam(learning_rate = 1e-3)`.
   - Objective: Align the randomly initialized 5-class head before unfreezing convolutional weights.
2. **Stage 2 — Partial Backbone Fine-Tuning (20 Epochs):**
   - `base.trainable = True`, freezing the bottom 60% of backbone layers (`layers[:int(len(base.layers) * 0.6)]`) and unfreezing the top ~40%.
   - **Critical Stability Rule:** All `BatchNormalization` layers remain explicitly frozen (`if isinstance(l, layers.BatchNormalization): l.trainable = False`) to prevent moving-mean/variance drift on `BATCH = 32`.
   - Optimizer: `Adam(learning_rate = 1e-4)` with `EarlyStopping(monitor="val_loss", patience=5, restore_best_weights=True)` and `ReduceLROnPlateau(monitor="val_loss", factor=0.3, patience=2, min_lr=1e-6)`.

### 5.3 Complete Epoch-by-Epoch Training Logs

Table 5.1 and Table 5.2 record the exact logged training and validation trajectories from Kaggle Notebook Cells 07 and 08.

#### Table 5.1: Stage 1 Classification Head Training (Epochs 1–8, `lr = 1e-3`)

| Epoch | Train Accuracy | Train Loss | Val Accuracy | Val Loss |
| :---: | :---: | :---: | :---: | :---: |
| 1 | 0.4106 | 1.4382 | 0.5387 | 1.2370 |
| 2 | 0.6400 | 1.1346 | 0.6905 | 1.0493 |
| 3 | 0.7010 | 1.0186 | 0.6734 | 0.9973 |
| 4 | 0.7127 | 0.9618 | 0.7364 | 0.9363 |
| 5 | 0.7522 | 0.9110 | 0.7020 | 0.9201 |
| 6 | 0.7485 | 0.8977 | 0.7564 | 0.8774 |
| 7 | 0.7781 | 0.8502 | 0.7536 | 0.8575 |
| **8** | **0.7978** | **0.8322** | **0.7966** | **0.8276** |

#### Table 5.2: Stage 2 Backbone Fine-Tuning (Epochs 1–20)

| Stage 2 Epoch | Train Accuracy | Train Loss | Val Accuracy | Val Loss | Learning Rate |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | 0.8329 | 0.7743 | 0.8539 | 0.7276 | `1.00e-04` |
| 2 | 0.8681 | 0.6843 | 0.8968 | 0.6523 | `1.00e-04` |
| 3 | 0.8921 | 0.6548 | 0.8968 | 0.6226 | `1.00e-04` |
| 4 | 0.9155 | 0.6169 | 0.9140 | 0.6085 | `1.00e-04` |
| 5 | 0.9223 | 0.5894 | 0.9226 | 0.5790 | `1.00e-04` |
| 6 | 0.9285 | 0.5737 | 0.9284 | 0.5783 | `1.00e-04` |
| 7 | 0.9457 | 0.5531 | 0.9341 | 0.5736 | `1.00e-04` |
| 8 | 0.9531 | 0.5411 | 0.9312 | 0.5547 | `1.00e-04` |
| 9 | 0.9538 | 0.5327 | 0.9341 | 0.5499 | `1.00e-04` |
| 10 | 0.9581 | 0.5174 | 0.9484 | 0.5380 | `1.00e-04` |
| 11 | 0.9612 | 0.5107 | 0.9398 | 0.5403 | `1.00e-04` |
| 12 | 0.9692 | 0.4978 | 0.9456 | 0.5260 | `1.00e-04` |
| 13 | 0.9747 | 0.4952 | 0.9456 | 0.5269 | `1.00e-04` |
| 14 | 0.9661 | 0.4992 | 0.9456 | 0.5269 | `1.00e-04` |
| 15 | 0.9741 | 0.4766 | 0.9370 | 0.5299 | `3.00e-05` |
| 16 | 0.9772 | 0.4688 | 0.9398 | 0.5173 | `3.00e-05` |
| 17 | 0.9790 | 0.4671 | 0.9484 | 0.5175 | `3.00e-05` |
| **18** *(Best Val Loss)* | **0.9778** | **0.4656** | **0.9456** | **0.5122** | `3.00e-05` |
| 19 | 0.9784 | 0.4648 | 0.9513 | 0.5140 | `3.00e-05` |
| 20 | 0.9766 | 0.4684 | 0.9513 | 0.5160 | `3.00e-05` |

*Note: `EarlyStopping(restore_best_weights=True)` restored the weights from Stage 2 Epoch 18 (`val_loss = 0.5122`).*

![Two-Stage Training Curves](docs/images/training_curves_stage1_stage2.png)  
*Figure 5.2: Cumulative 28-epoch training and validation accuracy/loss progression across Stage 1 (Epochs 1–8) and Stage 2 (Epochs 9–28).*

### 5.4 Post-Hoc Confidence Calibration (Temperature Scaling)

Because `label_smoothing=0.1` softens raw logit differences during training, uncalibrated softmax probabilities tend to under- or over-estimate empirical accuracy. A single scalar temperature $T > 0$ was optimized on the held-out validation logits (`val_ds`, `n = 349`) by minimizing Negative Log-Likelihood (NLL) via `scipy.optimize.minimize_scalar(..., bounds=(0.05, 10), method="bounded")`:

$$\hat{p}_i = \frac{\exp(z_i / T)}{\sum_{j=1}^{5} \exp(z_j / T)}$$

- **Optimal Fitted Temperature:** $T = 0.6212585641187648$ (`0.621`)
- **Validation NLL Improvement:** `0.2061` (uncalibrated $T=1.0$) $\rightarrow$ **`0.1543`** (calibrated $T=0.621$)

Table 5.3 evaluates test-set coverage (percentage of scans accepted) vs. accuracy on accepted scans across confidence thresholds:

| Confidence Threshold | Coverage (% Accepted) | Accuracy on Accepted Scans | Operational Interpretation |
| :---: | :---: | :---: | :--- |
| `0.50` | 98.82% | 95.54% | Permissive; admits ambiguous borderline captures |
| `0.60` | 97.65% | 96.08% | Moderate filtering |
| **`0.70` *(App Default)*** | **95.29%** | **95.99%** | **Optimal balance: rejects ~4.7% low-clarity frames while holding ~96% accepted accuracy** |
| `0.80` | 92.65% | 96.51% | Stricter; triggers more frequent retakes in field glare |
| `0.90` | 86.47% | 96.94% | Very strict; rejects ~13.5% of valid field leaves |

![Confidence Calibration Curve](docs/images/confidence_calibration_curve.png)  
*Figure 5.3: Coverage vs. accuracy trade-off across calibrated probability thresholds, showing the `0.70` operating threshold.*

### 5.5 Model Export & TFLite Quantization

The fitted temperature scaling layer (`Rescaling(1.0 / T)`) and `Softmax` were baked directly into the exported Keras inference graph (`sugarcane_model.keras`), exported to TensorFlow `SavedModel`, and converted via `TFLiteConverter.from_saved_model` with `Optimize.DEFAULT`:

| Variant | File Path (App / `model/`) | Size | Unseen Test Accuracy (`n=340`) | Selection Rationale |
| :--- | :--- | :---: | :---: | :--- |
| **Keras Float32** | `model/sugarcane_model.keras` | `58.34 MB` | `94.41%` | Reference desktop/server calibrated float model |
| **TFLite Float16** | `assets/ml/sugarcane_fp16.tflite` & `model/sugarcane_fp16.tflite` | **`11.86 MB`** | **`94.71%`** | **Selected mobile bundle: 79.7% smaller than Keras and highest accuracy** |
| **TFLite Dynamic** | `model/sugarcane_dynamic.tflite` | `6.64 MB` | `93.82%` | Weight-only quantization (`-0.59%` vs Keras) |
| **TFLite INT8** | `model/sugarcane_int8.tflite` | `7.17 MB` | `91.76%` | Full integer weights with 10-batch representative dataset (`-2.65%` vs Keras) |

![TFLite Quantization Benchmark](docs/images/tflite_quantization_benchmark.png)  
*Figure 5.4: Comparison of model file sizes and test-set accuracies across Keras Float32 and the three TFLite quantization variants.*

---

<div style="page-break-after: always;"></div>

## CHAPTER 6: EXPERIMENTAL RESULTS, CONFUSION MATRIX & EXPLAINABLE AI

### 6.1 Unseen Test Set Classification Report (`n = 340`)

Evaluated on the strictly leakage-free `340`-image test split (`Cell 09` of `sugarcane-leaf-disease-kaggle.ipynb`):

| Class | Precision | Recall | F1-Score | Support |
| :--- | :---: | :---: | :---: | :---: |
| `Healthy` | 0.9341 | 0.9551 | 0.9444 | 89 |
| `Mosaic` | 0.8772 | 0.9091 | 0.8929 | 55 |
| `RedRot` | 0.9730 | 0.9730 | 0.9730 | 74 |
| `Rust` | 0.9608 | 0.9800 | 0.9703 | 50 |
| `Yellow` | 0.9701 | 0.9028 | 0.9353 | 72 |
| **Accuracy (Overall)** | — | — | **0.9441 (94.41%)** | **340** |
| **Macro Avg** | **0.9430** | **0.9440** | **0.9432** | **340** |
| **Weighted Avg** | **0.9449** | **0.9441** | **0.9442** | **340** |

![Per-Class Precision Recall F1](docs/images/per_class_metrics.png)  
*Figure 6.1: Per-class Precision, Recall, and F1-Score on the `340` unseen test images.*

### 6.2 Confusion Matrix Analysis

Figure 6.2 reproduces the exact confusion matrix generated during Kaggle evaluation (`Cell 09`), and Table 6.2 tabulates the counts explicitly.

![Test Set Confusion Matrix](docs/images/notebook_cell_09_fig_1.png)  
*Figure 6.2: Confusion matrix for the 5-class sugarcane leaf classifier on the `340` held-out test images (`321` correct predictions, `19` misclassifications).*

#### Table 6.2: Numerical Confusion Matrix (`True` rows vs. `Predicted` columns)

| True \ Predicted | `Healthy` | `Mosaic` | `RedRot` | `Rust` | `Yellow` | Total (`Support`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **`Healthy`** | **85** | 4 | 0 | 0 | 0 | 89 |
| **`Mosaic`** | 4 | **50** | 0 | 0 | 1 | 55 |
| **`RedRot`** | 0 | 0 | **72** | 1 | 1 | 74 |
| **`Rust`** | 1 | 0 | 0 | **49** | 0 | 50 |
| **`Yellow`** | 1 | 3 | 2 | 1 | **65** | 72 |
| **Total Predicted** | 91 | 57 | 74 | 51 | 67 | **340** |

Derived per-class One-vs-Rest counts (`TP`, `FP`, `FN`, `TN`, Specificity):

| Class | TP | FP | FN | TN | Sensitivity (Recall) | Specificity |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `Healthy` | 85 | 6 | 4 | 245 | 95.51% | 97.61% |
| `Mosaic` | 50 | 7 | 5 | 278 | 90.91% | 97.54% |
| `RedRot` | 72 | 2 | 2 | 264 | 97.30% | 99.25% |
| `Rust` | 49 | 2 | 1 | 288 | 98.00% | 99.31% |
| `Yellow` | 65 | 2 | 7 | 266 | 90.28% | 99.25% |

### 6.3 Misclassification & Domain Error Analysis

Examining the `19` total errors out of `340` test samples reveals clear biological and visual explanations:
1. **`Healthy` ↔ `Mosaic` Boundary (8 of 19 errors: 4 Healthy → Mosaic, 4 Mosaic → Healthy):** Early-stage SCMV mosaic mottling consists of subtle pale-green streaks that closely resemble natural leaf specular highlights or mild nutritional variation in bright sunlight.
2. **`Yellow` False Negatives (7 errors: 3 → Mosaic, 2 → RedRot, 1 → Rust, 1 → Healthy):** Advanced Yellow Leaf Disease can exhibit secondary tip necrosis or pinkish-reddish midrib tinting (which overlaps visually with Red Rot midrib lesions) or early pale chlorosis (overlapping Mosaic).
3. **High-Severity Fungal Reliability (`RedRot` F1 = `97.30%`, `Rust` F1 = `97.03%`):** Both fungal diseases exhibit distinct localized lesions/pustules, achieving `>= 97%` F1 and `> 99.2%` specificity—crucial for avoiding missed Red Rot outbreaks.

### 6.4 Explainable AI: On-Device 4×4 Patch-Occlusion Heatmap

To provide visual transparency without altering the TFLite model graph, `ClassifierService.computeOcclusionHeatmap` performs 17 forward passes (`1` baseline + `16` occluded grids):
1. Preprocess the target image once into a `[1, 224, 224, 3]` `Float32List` (`baseBuffer`) and compute baseline target probability $P_{\text{base}}(c)$.
2. Partition the `224 × 224` plane into a `4 × 4` grid where each cell spans `56 × 56` pixels.
3. For each cell $(r, c) \in \{0..3\}^2$, replace pixels in `[r*56..(r+1)*56, c*56..(c+1)*56]` with neutral mid-gray `(128.0, 128.0, 128.0)` and run TFLite inference to obtain $P_{\text{occ}}(r, c)$.
4. Compute raw confidence drop $\Delta(r, c) = \max(0, P_{\text{base}} - P_{\text{occ}}(r, c))$ and normalize across the 16 cells by $\max_{r,c} \Delta(r,c)$ into `[0.0, 1.0]`.
5. `HeatmapOverlay` renders the normalized matrix smoothly over the leaf image and caches it back into the saved SQLite report so subsequent views require zero recomputation.

---

<div style="page-break-after: always;"></div>

## CHAPTER 7: SYSTEM ARCHITECTURE & MOBILE APPLICATION ENGINEERING

### 7.1 End-to-End Application Workflow & Navigation Shell

The Flutter application enforces a strict, logical progression from first launch to field operation (`lib/main.dart` → `lib/screens/home_shell.dart`):

```mermaid
flowchart TD
    Launch["App Launch (SugarcaneLeafApp)"] --> Load["Load Preferences & Restore Active Session"]
    Load --> LangCheck{"Language Selected?"}
    LangCheck -- "No (First Launch)" --> LangUI["LanguageSelectionScreen\n(मराठी / हिंदी / English)"]
    LangUI --> AuthCheck
    LangCheck -- "Yes" --> AuthCheck{"Farmer Logged In?"}
    AuthCheck -- "No" --> AuthUI["AuthScreen\n(Login / Register Offline-First)"]
    AuthUI --> HomeShell
    AuthCheck -- "Yes" --> HomeShell["HomeShell (5-Section Navigation)"]

    HomeShell --> Tab0["1. Home Dashboard\nGreeting, Sync Pill, Quick Actions,\nLatest Scan, Disease Guide"]
    HomeShell --> Tab1["2. Scan\nLive 1:1 Camera + Gallery,\nConfidence Gate (>= 70%)"]
    HomeShell --> Tab2["3. Reports\nFarmer & Land Summary,\nLocal/Synced History, Filters"]
    HomeShell --> Tab3["4. Agri-Chat\nIn-Chat Photo Scan, Voice STT/TTS,\nOnline Gemini / Honest Offline Notice"]
    HomeShell --> Tab4["5. Profile\nFarmer & Land Editor,\nData Storage & Sync, Logout"]
```
*Figure 7.1: Complete user workflow from first-launch localization and offline authentication through the 5-section application shell.*

#### Table 7.1: Section Responsibilities in `HomeShell`

| Tab | Screen Class | Primary Purpose | Key Capabilities |
| :---: | :--- | :--- | :--- |
| **0. Home** | `HomeScreen` | Command center & quick navigation | Farmer greeting, live online/offline + pending sync indicator, 2×2 quick action grid, interactive Spray Calculator modal, latest scan summary, MPKV/VSI disease reference cards |
| **1. Scan** | `ScanScreen` | Rapid leaf diagnosis | Live `1:1` camera preview, corner framing brackets, flash toggle, collapsible 3-step tips, gallery picker, auto-release camera when switching tabs, `0.70` uncertain retake sheet |
| **2. Reports** | `HistoryScreen` | Field audit trail & storage status | Farmer & land header, local vs. synced counts banner, class filter chips (`All`, `RedRot`, `Rust`, `Mosaic`, `Yellow`, `Healthy`), swipe/button delete, tap-to-open `ReportDetailScreen` |
| **3. Agri-Chat** | `ChatScreen` | Multimodal agronomist assistant | Separated `You` vs. `Agri-Doctor` cards, formatted bold text, camera/gallery photo scanning inside chat, attach saved report, STT mic, TTS speaker, honest offline connectivity handling |
| **4. Profile** | `ProfileScreen` | Account, land profile & storage | Editable farmer & land attributes (Acres/Guntha, variety, soil, irrigation, planting stage), "Your Data & Storage" transparency card, manual sync trigger, logout |

### 7.2 Authentication & Farmer Land Profiling

- **`AuthService` (`lib/services/auth_service.dart`):** Registers and authenticates accounts 100% locally without requiring Internet access. Passwords are never stored in plaintext—each registration generates a 16-byte cryptographically random salt (`Random.secure()`) and stores `SHA-256("$salt:$password")` via `package:crypto`.
- **`UserAccount` (`lib/models/user_account.dart`):** Captures `fullName`, `identifier` (mobile number or email), `village`, `farmAreaAcres` (with computed `farmAreaGuntha = (acres * 40).round()`), `caneVariety`, `soilType`, `irrigationType`, and `plantingType`.
- Whenever a farmer updates land details in `ProfileScreen`, `syncStatus` resets to `'pending'` and triggers background synchronization when online.

### 7.3 Guntha / Acre Spray & Dosage Calculator

Built into `ReportDetailScreen` and accessible from `HomeScreen`, `DosageCalculatorCard` translates laboratory concentration recommendations into practical Maharashtra/Indian field quantities using **`40 Guntha = 1 Acre`** and **`200 L water / Acre`** (`5 L / Guntha`, `15 L` knapsack pump = `~3 Guntha`):

| Disease Class | Water & Pump Formula | Calculated Mix Output |
| :--- | :--- | :--- |
| `Rust` | `water = acres × 200 L`; `pumps = ceil(water / 15)` | Azoxystrobin + Difenoconazole or Propiconazole (`1 mL/L`) OR Mancozeb (`2.5 g/L`); *Pseudomonas fluorescens* bio-spray (`5 g/L`) |
| `RedRot` | Soil/ratoon area + sett dip | *Trichoderma viride* (`1 kg/Acre` = `2.5 kg/ha`) mixed with FYM/compost; pre-plant sett dip (`1 mL/L` Azoxystrobin + Difenoconazole or `2 g/L` Carbendazim) |
| `Mosaic` / `Yellow` | Vector suppression spray | Imidacloprid 17.8% SL (`0.5 mL/L`) OR Thiamethoxam 25% WG (`0.3 g/L`) + explicit note to rogue clumps |
| `Healthy` | Preventive ratoon hygiene | No chemical spray needed; optional preventive *Trichoderma viride* (`1 kg/Acre`) with compost |

### 7.4 Agri-Chat Design, Admin-Only Config & Honest Connectivity Handling

Following strict UX and security requirements:
1. **Zero Admin Credentials in UI:** `lib/config/app_config.dart` (`AppConfig`) centralizes `GEMINI_API_KEY`, `GEMINI_MODEL`, `REMOTE_DB_URL`, `REMOTE_DB_API_KEY`, and `REMOTE_DB_PROVIDER` via compile-time `--dart-define` flags or admin source constants. No API key or database endpoint inputs appear anywhere in `ChatScreen` or `ProfileScreen`.
2. **In-Chat Photo Scanning & Multimodal Context:** Users can tap `add_a_photo_rounded` in the chat composer to scan a leaf with the camera, pick from gallery, or attach an existing report. Photos are persisted locally, classified on-device via `ClassifierService`, saved to `Reports` if confident (`>= 70%`), displayed inline inside the user's bubble, and forwarded as base64 `inline_data` alongside TFLite probabilities, conversation history (up to 12 turns), and farmer land profile to Gemini 2.5 Flash.
3. **Clear Sender Separation:** User messages appear right-aligned in primary-tinted cards with the farmer's name and avatar; Agent answers appear left-aligned in `Agri-Doctor` cards with source pill (`Gemini 2.5 Flash` or `Offline`), `_FormattedAgentText` bold rendering, and TTS playback.
4. **Honest Offline Responses:** Rather than masking offline failures behind hardcoded keyword walls, `ChatService` verifies Internet reachability before invoking Gemini. If offline or unreachable, it returns a localized, transparent notice explaining that Internet connectivity is unavailable to answer properly and confirming that the user's message is safely stored locally (plus the on-device TFLite scan summary if a leaf photo was just captured).

### 7.5 Local-First SQLite Storage & Conditional Database Sync

All application state follows a strict **local-first** write order in `LocalDatabaseService` (`sugarcane_doctor.db`, version `2`):

```mermaid
sequenceDiagram
    actor Farmer
    participant UI as Chat / Scan / Profile UI
    participant SQLite as LocalDatabaseService (SQLite)
    participant Sync as RemoteSyncService
    participant Cloud as Admin Remote DB (Firebase / Supabase / REST)

    Farmer->>UI: Send chat / save leaf scan / edit land profile
    UI->>SQLite: Write record immediately (sync_status = 'pending')
    SQLite-->>UI: Persisted locally (Saved locally badge)
    UI->>Sync: Trigger syncPending(userId)
    Sync->>Sync: Check InternetAddress.lookup('dns.google')
    alt Offline or no admin endpoint
        Sync-->>UI: Keep sync_status = 'pending' safely on device
    else Online & admin endpoint configured
        Sync->>Cloud: Push pending users, scan_reports, chat_messages (HTTPS)
        Cloud-->>Sync: HTTP 2xx ACK
        Sync->>SQLite: Mark records sync_status = 'synced' + synced_at
        SQLite-->>UI: Update badge to Synced to DB
    end
```
*Figure 7.2: Local-first write path and conditional remote database synchronization sequence.*

#### Table 7.3: Local SQLite Schema (`sugarcane_doctor.db`, Version 2)

| Table | Primary Key | Key Columns | Sync Tracking |
| :--- | :--- | :--- | :--- |
| `users` | `id` | `full_name`, `identifier` (UNIQUE), `village`, `farm_area_acres`, `soil_type`, `irrigation_type`, `cane_variety`, `planting_type`, `password_hash`, `salt`, `created_at`, `updated_at` | `sync_status`, `synced_at` |
| `scan_reports` | `id` | `user_id`, `image_path`, `predicted_class`, `confidence`, `status`, `probabilities_json`, `occlusion_heatmap_json`, `timestamp` | `sync_status`, `synced_at` |
| `chat_messages` | `id` | `user_id`, `role`, `text`, `timestamp`, `source`, `attached_diagnosis_id`, `attached_diagnosis_label`, `image_path`, `is_error` | `sync_status`, `synced_at` |

### 7.6 Trilingual Localization, Voice, Theme & Release Automation

- **Trilingual ARB System (`l10n.yaml`):** Full localization across `lib/l10n/app_en.arb`, `app_hi.arb`, and `app_mr.arb`, generating `app_localizations*.dart`.
- **Voice (`VoiceService`):** Maps `mr → mr-IN`, `hi → hi-IN`, `en → en-IN` (with safe fallback chains) for `flutter_tts` and `speech_to_text`.
- **Automated Versioned APK Releases:** `android/app/build.gradle.kts` hooks `assembleRelease`, `assembleDebug`, and `assembleProfile` to copy every built APK into `releases/v<versionName>/sugarcane-leaf-doctor-v<versionName>+<versionCode>[<-abi>]-<variant>.apk` with a `.sha256` checksum file. `scripts/build_release.ps1` builds `--split-per-abi` APKs (`~35–42 MB`, safely under GitHub's `100 MB` file limit) and regenerates `releases/README.md`.
- **Shareable Model Bundle (`model/`):** Mirrors all four model artifacts (`sugarcane_model.keras`, `sugarcane_fp16.tflite`, `sugarcane_dynamic.tflite`, `sugarcane_int8.tflite`), `labels.json`, `model_meta.json`, and `model/README.md` for standalone distribution.

---

<div style="page-break-after: always;"></div>

## CHAPTER 8: TESTING, VERIFICATION & RELEASE ENGINEERING

### 8.1 Static Analysis & Localization Generation

After the final code edits:

| Check Command | Outcome | Notes |
| :--- | :---: | :--- |
| `flutter gen-l10n --suppress-analytics` | **Passed (Exit 0)** | Regenerated `en`, `hi`, and `mr` localization classes cleanly |
| `flutter analyze --no-pub --suppress-analytics` | **Passed (0 issues)** | Zero errors, warnings, or lints across all Dart files |

### 8.2 Automated Unit & Widget Test Suite (`test/widget_test.dart`)

`flutter test --no-pub --suppress-analytics` executed **3 comprehensive tests**, all passing (`+3: All tests passed!`):

| Test Case | Scope Verified | Result |
| :--- | :--- | :---: |
| **1. App Workflow (`testWidgets`)** | First-launch language picker (`मराठी`/`हिंदी`/`English`) → Farmer registration → 5-section `HomeShell` → `Reports` land & storage summary → `Agri-Chat` photo attach & absence of settings gear → `Profile` Farmer & Land Details, `Your Data & Storage`, absence of AI/DB inputs, and `Logout` | **Passed** |
| **2. `AuthService` & Land Profile (`test`)** | Offline registration, `updateProfile` (`4.0` Acres = `160` Guntha, `CoM 0265`, `Black Cotton`, `Drip`, `Adsali`), logout, and credential verification on re-login | **Passed** |
| **3. Local-First Chat & Conditional Sync (`testWidgets`)** | Offline chat stores messages locally first (`sync_status = pending`) and returns honest no-Internet message (`isError = true`); when online (mocked internet checker + `MockClient`), Gemini responds dynamically using farmer land context and `RemoteSyncService` uploads all pending chat messages to the admin DB and marks them `synced` | **Passed** |

### 8.3 Android Release APK Build & Artifact Verification

Running `.\scripts\build_release.ps1` produced and archived the `v1.0.0+1` split-ABI release APKs into `releases/v1.0.0/` with SHA-256 digests:

| Archived APK File | Size | SHA-256 Prefix |
| :--- | :---: | :--- |
| `releases/v1.0.0/sugarcane-leaf-doctor-v1.0.0+1-arm64-v8a-release.apk` | `38.89 MB` | `679d773e7633...` |
| `releases/v1.0.0/sugarcane-leaf-doctor-v1.0.0+1-armeabi-v7a-release.apk` | `34.77 MB` | `e4b46fb7f09a...` |
| `releases/v1.0.0/sugarcane-leaf-doctor-v1.0.0+1-x86_64-release.apk` | `42.14 MB` | `729297189858...` |

*(Note: After setting admin `AppConfig` keys or `--dart-define` values, run `.\scripts\build_release.ps1 -Version 1.0.1 -BuildNumber 2 -UpdatePubspec` to archive the latest UI/chat updates into `releases/v1.0.1/`.)*

---

<div style="page-break-after: always;"></div>

## CHAPTER 9: MOBILE APPLICATION OUTPUTS & SCREENSHOTS

The following screenshots were captured directly on an Android smartphone running the built **Sugarcane Leaf Doctor (Krishi VLM)** application in both **English** and **Marathi (`मराठी`)** modes.

### 9.1 Home Dashboard (English & Marathi)

*Displays the personalized farmer greeting (`Welcome, More Vaibhav` / `नमस्कार, More Vaibhav`), live `Online` sync status, 2×2 Quick Sections grid (`Scan Leaf`, `Agri-Chat`, `Saved Reports`, `Spray Calc`), Latest Leaf Scan card (`Sugarcane Rust 97.1%` / `99.5%`), and the MPKV/VSI disease guide.*

![Mobile Output - Home Dashboard English](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.02%20AM%20%282%29.jpeg)

![Mobile Output - Home Dashboard Marathi](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.00%20AM.jpeg)  
*Figures 9.1 & 9.2: Organized Home Dashboard in English and Marathi (`HomeScreen`).*

---

### 9.2 Live Leaf Scanner (1:1 Guide & Trilingual Capture Tips)

*Displays the live `1:1` square leaf framing guide, flash toggle, gallery picker, and collapsible 3-step photography guide (`How to take a clear leaf photo` / `स्पष्ट फोटो काढण्यासाठी ३ सोप्या पायऱ्या`).*

![Mobile Output - Live Leaf Scanner English](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.02%20AM%20%281%29.jpeg)

![Mobile Output - Live Leaf Scanner Marathi](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.13.59%20AM.jpeg)  
*Figures 9.3 & 9.4: On-device Leaf Scanner capturing Sugarcane Rust in English and showing Marathi capture steps (`ScanScreen`).*

---

### 9.3 Diagnosis Report, 4×4 XAI Occlusion Heatmap & 5-Class Breakdown

*Displays the diagnosed `Sugarcane Rust` (`99.5%`, `Pathogen: Fungus`, `Confident Detection`), the interactive 4×4 patch-occlusion AI focus overlay highlighting the `100%` lesion focal patch, `Listen to Report` voice playback, 5-class probability bars, and Field Confirmation Check.*

![Mobile Output - 4x4 AI Focus Occlusion Heatmap](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.02%20AM.jpeg)

![Mobile Output - 5-Class Probability Breakdown](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.01%20AM%20%282%29.jpeg)  
*Figures 9.5 & 9.6: Explainable AI 4×4 Occlusion Heatmap and 5-Class Probability Breakdown (`ReportDetailScreen`).*

---

### 9.4 Guntha / Acre Spray Dosage Calculator

*Displays the interactive plot-size slider (`48 Guntha (1.20 Acre)`), computed `240 L` water volume, `16` (`15 L`) knapsack pumps, and exact fungicide/bio-agent mix quantities (`Azoxystrobin + Difenoconazole 240 mL`, `Mancozeb 600 g`, `Pseudomonas fluorescens 1200 g`).*

![Mobile Output - Guntha Acre Spray Calculator](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.01%20AM%20%281%29.jpeg)  
*Figure 9.7: Interactive Guntha / Acre Spray Dosage Calculator (`DosageCalculatorCard`).*

---

### 9.5 Saved Reports Section (English & Marathi)

*Displays the farmer & land summary banner (`More Vaibhav • Lakh Khandala • 4.0 Acre (160 Guntha) • Co 86032`), local-first sync counter (`6 saved locally • 0 synced • 6 awaiting sync`), disease filter chips, and per-report local/sync status icons.*

![Mobile Output - Saved Reports English](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.00%20AM%20%282%29.jpeg)

![Mobile Output - Saved Reports Marathi](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.13.59%20AM%20%281%29.jpeg)  
*Figures 9.8 & 9.9: Saved Reports screen in English and Marathi (`HistoryScreen`).*

---

### 9.6 Optimized Agri-Chat Window

*Displays the clean Agri-Chat header (`Online` status, no admin settings clutter), attached leaf scan context (`Attached Scan: Rust (99.5%)`), brand icon welcome card, suggested questions, camera/gallery photo attach icon, trilingual mic button, and pill composer.*

![Mobile Output - Agri-Chat Window](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.01%20AM.jpeg)  
*Figure 9.10: Optimized Agri-Chat interface with attached leaf scan context and photo/voice input (`ChatScreen`).*

---

### 9.7 Farmer Profile, Land Details & Sync Screen

*Displays the farmer card (`More Vaibhav • Lakh Khandala • 4.0 Acre (160 Guntha)`), editable land attributes (`Primary Sugarcane Variety: Co 86032`, `Soil Type: Black`, `Irrigation: Drip`, `Planting Stage: Suru`), and local-first save/sync workflow without exposing admin AI or database settings.*

![Mobile Output - Profile and Farmer Land Details](docs/images/mobile_outputs/WhatsApp%20Image%202026-12-02%20at%2010.14.00%20AM%20%281%29.jpeg)  
*Figure 9.11: Farmer & Land Details profile screen (`ProfileScreen`).*

---

<div style="page-break-after: always;"></div>

## CHAPTER 10: CONCLUSION & FUTURE SCOPE

### 10.1 Conclusion

**Sugarcane Leaf Doctor (Krishi VLM)** demonstrates that rigorous dataset hygiene, calibrated lightweight deep learning, explainable AI, and offline-first mobile engineering can combine into a practical, trustworthy agricultural tool:
- Enforcing **MD5 deduplication** and **perceptual `dhash` clustering** (`2,521` → `2,311` unique files → `2,253` leaf clusters) eliminated cross-split data leakage prior to training.
- Two-stage **EfficientNetV2B0** transfer learning with frozen `BatchNormalization` layers achieved **94.41% float accuracy** (`0.9432` macro F1) across 340 unseen test leaves, while **temperature scaling** (`T = 0.621`) improved validation NLL from `0.2061` to `0.1543` and enabled safe `0.70` confidence gating (`95.99%` accuracy on accepted scans).
- **TFLite Float16 quantization** compressed the model by **79.7%** (`58.34 MB` → `11.86 MB`) while reaching **94.71%** test accuracy.
- The Flutter application delivers a cohesive farmer workflow—from trilingual selection and offline authentication through **Home, Scan, Reports, Agri-Chat, and Profile**—complete with 4×4 XAI heatmaps, voice STT/TTS, Guntha/Acre dosage math, MPKV/VSI guidance, in-chat leaf photo scanning, honest offline connectivity notices, admin-only backend configuration, local-first SQLite persistence, and automated versioned APK release archiving.

### 10.2 Future Scope

1. **Out-of-Distribution (`NotSugarcane`) Rejection:** Enable the existing `NEGATIVES_DIR` pipeline in `sugarcane-leaf-disease-kaggle.ipynb` (using PlantVillage non-sugarcane leaves) to explicitly flag non-sugarcane objects.
2. **Real-World Field Fine-Tuning:** Continuously curate smartphone-captured Maharashtra/Indian field photos across *Suru*, *Adsali*, and *khodwa* ratoon stages to expand domain robustness.
3. **Soil & Weather Advisory Integration:** Combine farmer `soilType`, `irrigationType`, and village geolocation (when online) with hyperlocal humidity/temperature alerts for proactive **Sugarcane Rust** spraying schedules.
4. **KVK / Agronomist Escalation Portal:** Extend the remote database sync layer with an extension-officer review dashboard for flagged `< 70%` uncertain field captures.

---

## REFERENCES

1. Daphal, S. D., & Koli, S. M. — *Sugarcane Leaf Disease Dataset* (`nirmalsankalana/sugarcane-leaf-disease-dataset` on Kaggle).
2. Tan, M., & Le, Q. V. (2021). *EfficientNetV2: Smaller Models and Faster Training*. International Conference on Machine Learning (ICML).
3. Guo, C., Pleiss, G., Sun, Y., & Weinberger, K. Q. (2017). *On Calibration of Modern Neural Networks*. ICML (Temperature Scaling).
4. Mahatma Phule Krishi Vidyapeeth (MPKV), Rahuri & Vasantdada Sugar Institute (VSI), Pune — *Sugarcane Integrated Disease Management & Recommended Varieties (`Co 86032`, `CoM 0265`)*.
5. TensorFlow Lite / LiteRT Documentation — *Post-Training Quantization (Float16, Dynamic Range, Full Integer)* (`https://www.tensorflow.org/lite/performance/post_training_quantization`).
6. Flutter & Dart Documentation — *Material 3, `sqflite`, `tflite_flutter`, and Internationalization (`flutter_localizations`)*.

---

<div style="page-break-after: always;"></div>

## APPENDICES

### Appendix A: Repository & Application Structure

```text
sugarcane_model_bundle/
├── report.md                              # Comprehensive project report (this document)
├── README.md                              # Repository overview & quickstart
├── sugarcane-leaf-disease-kaggle.ipynb    # Kaggle training, calibration & TFLite export notebook
├── model/                                 # Standalone shareable copy of all models & metadata
│   ├── README.md
│   ├── sugarcane_model.keras              # Calibrated Keras Float32 (58.34 MB)
│   ├── sugarcane_fp16.tflite              # TFLite Float16 (11.86 MB)
│   ├── sugarcane_dynamic.tflite           # TFLite Dynamic Range (6.64 MB)
│   ├── sugarcane_int8.tflite              # TFLite INT8 (7.17 MB)
│   ├── labels.json
│   └── model_meta.json
├── releases/                              # Auto-archived versioned APKs for GitHub testing
│   ├── README.md
│   └── v1.0.0/
├── scripts/
│   └── build_release.ps1                  # Split-ABI release APK builder & index generator
├── docs/images/                           # Training curves, confusion matrix & mobile screenshots
├── assets/
│   ├── images/app_icon.png                # Cropped launcher & brand icon
│   ├── ml/                                # Bundled sugarcane_fp16.tflite, labels.json, model_meta.json
│   └── data/                              # Trilingual MPKV/VSI disease advisories (en, hi, mr)
├── lib/
│   ├── main.dart                          # Language -> Auth -> HomeShell lifecycle & auto-sync
│   ├── config/app_config.dart             # Admin-only AI & Remote DB configuration
│   ├── controllers/app_preferences_controller.dart
│   ├── l10n/                              # app_en.arb, app_hi.arb, app_mr.arb & generated Dart files
│   ├── models/                            # user_account.dart, diagnosis_result.dart, chat_message.dart, disease_advisory.dart
│   ├── services/                          # auth_service.dart, local_database_service.dart, remote_sync_service.dart,
│   │                                      # storage_service.dart, classifier_service.dart, advisory_service.dart,
│   │                                      # chat_service.dart, voice_service.dart
│   ├── screens/                           # language_selection_screen.dart, auth_screen.dart, home_shell.dart,
│   │                                      # home_screen.dart, scan_screen.dart, history_screen.dart,
│   │                                      # report_detail_screen.dart, chat_screen.dart, profile_screen.dart
│   ├── theme/app_theme.dart
│   └── widgets/                           # app_bar_controls.dart, advisory_card.dart, dosage_calculator_card.dart, heatmap_overlay.dart
└── test/widget_test.dart                  # Automated workflow, auth, chat & sync test suite
```

### Appendix B: Model Inference Contract (`assets/ml/model_meta.json`)

```json
{
  "model_name": "efficientnetv2b0",
  "input": {
    "shape": [1, 224, 224, 3],
    "dtype": "float32",
    "channel_order": "RGB",
    "preprocessing": "center-crop square then resize; pass raw 0-255 pixel values (normalization is inside model)"
  },
  "output": "temperature-calibrated softmax probabilities matching labels.json",
  "temperature": 0.6212585641187648,
  "suggested_confidence_threshold": 0.7,
  "classes": ["Healthy", "Mosaic", "RedRot", "Rust", "Yellow"]
}
```

### Appendix C: Admin Build-Time Configuration Reference (`lib/config/app_config.dart`)

To bake admin AI and remote database credentials into a release APK without exposing any settings in the mobile UI:

```powershell
flutter build apk --release --split-per-abi `
  --dart-define=GEMINI_API_KEY="YOUR_ADMIN_GEMINI_KEY" `
  --dart-define=REMOTE_DB_URL="https://your-project.firebaseio.com" `
  --dart-define=REMOTE_DB_API_KEY="YOUR_DB_TOKEN" `
  --dart-define=REMOTE_DB_PROVIDER="auto"
```
