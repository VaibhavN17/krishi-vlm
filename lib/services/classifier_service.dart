import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/diagnosis_result.dart';

/// On-device TFLite sugarcane leaf classifier and 4x4 patch-occlusion XAI service.
class ClassifierService {
  static const String modelAssetPath = 'assets/ml/sugarcane_fp16.tflite';
  static const String labelsAssetPath = 'assets/ml/labels.json';
  static const int inputSize = 224;
  static const int numClasses = 5;
  static const double confidenceThreshold = DiagnosisResult.confidenceThreshold;

  Interpreter? _interpreter;
  List<String> _labels = const [];
  Future<void>? _initFuture;

  bool get isInitialized => _interpreter != null && _labels.isNotEmpty;
  List<String> get labels => List.unmodifiable(_labels);

  /// Loads `sugarcane_fp16.tflite` and `labels.json` once.
  Future<void> initialize() {
    if (isInitialized) {
      return Future.value();
    }
    return _initFuture ??= _loadModelAndLabels();
  }

  Future<void> _loadModelAndLabels() async {
    try {
      final labelsJson = await rootBundle.loadString(labelsAssetPath);
      final parsedLabels = (jsonDecode(labelsJson) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
      if (parsedLabels.length != numClasses) {
        throw StateError(
          'Expected $numClasses labels in $labelsAssetPath, found ${parsedLabels.length}.',
        );
      }

      final options = InterpreterOptions()..threads = 4;
      final interpreter = await Interpreter.fromAsset(
        modelAssetPath,
        options: options,
      );

      _labels = List.unmodifiable(parsedLabels);
      _interpreter = interpreter;
    } catch (e) {
      _initFuture = null;
      rethrow;
    }
  }

  /// Classifies a leaf image file on disk and returns calibrated probabilities.
  Future<DiagnosisResult> classifyImageFile(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw FileSystemException('Image file does not exist', imagePath);
    }
    final bytes = await file.readAsBytes();
    return classifyImageBytes(bytes, imagePath: imagePath);
  }

  /// Classifies raw image bytes using the model's exact preprocessing contract.
  Future<DiagnosisResult> classifyImageBytes(
    Uint8List bytes, {
    required String imagePath,
  }) async {
    await initialize();

    final inputBuffer = _preprocessToFloat32Buffer(bytes);
    final probs = _runInference(inputBuffer);

    final probMap = <String, double>{};
    var topIndex = 0;
    var maxProb = -1.0;

    for (var i = 0; i < _labels.length; i++) {
      final p = probs[i].clamp(0.0, 1.0);
      probMap[_labels[i]] = p;
      if (p > maxProb) {
        maxProb = p;
        topIndex = i;
      }
    }

    final predictedClass = _labels[topIndex];
    final status =
        maxProb < confidenceThreshold ? 'uncertain' : 'confident';
    final now = DateTime.now();

    return DiagnosisResult(
      id: '${now.microsecondsSinceEpoch}',
      imagePath: imagePath,
      predictedClass: predictedClass,
      confidence: maxProb,
      status: status,
      probabilities: probMap,
      timestamp: now,
    );
  }

  /// Computes a 4x4 patch-occlusion sensitivity map for [targetClass].
  ///
  /// Masks each of the 16 grid cells (56x56 px) with neutral gray `(128, 128, 128)`
  /// and returns normalized confidence drops in `[0.0, 1.0]` as a 4x4 matrix.
  Future<List<List<double>>> computeOcclusionHeatmap(
    String imagePath, {
    String? targetClass,
  }) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw FileSystemException('Image file does not exist', imagePath);
    }
    final bytes = await file.readAsBytes();
    return computeOcclusionHeatmapFromBytes(bytes, targetClass: targetClass);
  }

  /// Computes a 4x4 patch-occlusion heatmap directly from image bytes.
  Future<List<List<double>>> computeOcclusionHeatmapFromBytes(
    Uint8List bytes, {
    String? targetClass,
  }) async {
    await initialize();

    final baseBuffer = _preprocessToFloat32Buffer(bytes);
    final baseProbs = _runInference(baseBuffer);

    var targetIndex = 0;
    if (targetClass != null) {
      final idx = _labels.indexOf(targetClass);
      if (idx >= 0) {
        targetIndex = idx;
      }
    } else {
      var best = -1.0;
      for (var i = 0; i < baseProbs.length; i++) {
        if (baseProbs[i] > best) {
          best = baseProbs[i];
          targetIndex = i;
        }
      }
    }

    final baselineProb = baseProbs[targetIndex];
    const gridSize = 4;
    const cellSize = inputSize ~/ gridSize; // 56 px

    final rawDrops = List.generate(
      gridSize,
      (_) => List<double>.filled(gridSize, 0.0),
    );
    var maxDrop = 0.0;

    final occludedBuffer = Float32List(baseBuffer.length);

    for (var row = 0; row < gridSize; row++) {
      for (var col = 0; col < gridSize; col++) {
        occludedBuffer.setAll(0, baseBuffer);

        final yStart = row * cellSize;
        final yEnd = (row + 1) * cellSize;
        final xStart = col * cellSize;
        final xEnd = (col + 1) * cellSize;

        for (var y = yStart; y < yEnd; y++) {
          final rowOffset = y * inputSize;
          for (var x = xStart; x < xEnd; x++) {
            final pixelOffset = (rowOffset + x) * 3;
            occludedBuffer[pixelOffset] = 128.0;
            occludedBuffer[pixelOffset + 1] = 128.0;
            occludedBuffer[pixelOffset + 2] = 128.0;
          }
        }

        final occludedProbs = _runInference(occludedBuffer);
        final drop = math.max(0.0, baselineProb - occludedProbs[targetIndex]);
        rawDrops[row][col] = drop;
        if (drop > maxDrop) {
          maxDrop = drop;
        }

        // Yield briefly between cell inferences so UI animations remain responsive.
        await Future<void>.delayed(Duration.zero);
      }
    }

    if (maxDrop <= 1e-6) {
      return rawDrops;
    }

    return List.generate(
      gridSize,
      (r) => List<double>.generate(
        gridSize,
        (c) => (rawDrops[r][c] / maxDrop).clamp(0.0, 1.0),
      ),
    );
  }

  /// Preprocesses raw image bytes strictly per `model_meta.json`:
  /// 1:1 square center-crop (`min(w, h)`), resize to 224x224, raw `0.0-255.0` RGB float32.
  Float32List _preprocessToFloat32Buffer(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode image bytes.');
    }

    final oriented = img.bakeOrientation(decoded);
    final cropSize = math.min(oriented.width, oriented.height);
    final offsetX = (oriented.width - cropSize) ~/ 2;
    final offsetY = (oriented.height - cropSize) ~/ 2;

    final cropped = img.copyCrop(
      oriented,
      x: offsetX,
      y: offsetY,
      width: cropSize,
      height: cropSize,
    );

    final resized = img.copyResize(
      cropped,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.linear,
    );

    final rgb = resized.convert(format: img.Format.uint8, numChannels: 3);

    final buffer = Float32List(1 * inputSize * inputSize * 3);
    var idx = 0;
    for (var y = 0; y < inputSize; y++) {
      for (var x = 0; x < inputSize; x++) {
        final pixel = rgb.getPixel(x, y);
        // Raw 0.0-255.0 RGB values; normalization and T=0.6213 scaling live inside the model.
        buffer[idx++] = pixel.r.toDouble();
        buffer[idx++] = pixel.g.toDouble();
        buffer[idx++] = pixel.b.toDouble();
      }
    }
    return buffer;
  }

  List<double> _runInference(Float32List inputBuffer) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('ClassifierService is not initialized.');
    }

    final inputTensor = inputBuffer.reshape([1, inputSize, inputSize, 3]);
    final outputTensor = List.generate(
      1,
      (_) => List<double>.filled(numClasses, 0.0),
    );

    interpreter.run(inputTensor, outputTensor);
    return outputTensor[0];
  }

  /// Releases the underlying TFLite interpreter.
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _initFuture = null;
  }
}
