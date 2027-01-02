import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../config/constants.dart';

/// Real on-device TFLite inference (MobileNetV2-style classifier).
/// Requires assets/models/marine_species.tflite + labels.txt.
/// See assets/models/README_MODEL.md for training instructions.
/// Does NOT return hardcoded/fake predictions.
class IdentificationProvider extends ChangeNotifier {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _modelReady = false;
  bool _isLoading = false;
  String? _error;

  String? topLabel;
  double? topConfidence;
  List<MapEntry<String, double>> topK = [];
  File? lastImage;

  bool get modelReady => _modelReady;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<String> get labels => List.unmodifiable(_labels);

  Future<void>? _loadInFlight;

  /// Loads once. Extra taps while a load is running wait for that same load.
  Future<void> loadModel() {
    if (_modelReady && _interpreter != null) return Future.value();
    return _loadInFlight ??= _loadModel().whenComplete(() {
      _loadInFlight = null;
    });
  }

  Future<void> _loadModel() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final labelsData =
      await rootBundle.loadString(AppConstants.tfliteLabelsPath);
      _labels = labelsData
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      Object? lastError;
      for (var attempt = 0; attempt < 2; attempt++) {
        try {
          _interpreter?.close();
          _interpreter = await Interpreter.fromAsset(AppConstants.tfliteModelPath);
          _modelReady = true;
          _error = null;
          lastError = null;
          debugPrint(
            'TFLite loaded. labels=${_labels.length} '
                'in=${_interpreter!.getInputTensors()} '
                'out=${_interpreter!.getOutputTensors()}',
          );
          break;
        } catch (e) {
          lastError = e;
          _modelReady = false;
          _interpreter = null;
          debugPrint('Model load failed (attempt ${attempt + 1}): $e');
          if (attempt == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 400));
          }
        }
      }
      if (lastError != null) {
        _error =
        'Could not open marine_species.tflite. Add it under flutter assets in pubspec.yaml, then stop the app and Run again.';
      }
    } catch (e) {
      _modelReady = false;
      _error = 'Failed to load AI assets: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> identify(File imageFile) async {
    lastImage = imageFile;
    topLabel = null;
    topConfidence = null;
    topK = [];
    _error = null;

    if (!_modelReady || _interpreter == null) {
      await loadModel();
      if (!_modelReady || _interpreter == null) {
        _error =
        'On-device model not available. Train MobileNetV2 and place marine_species.tflite in assets/models/.';
        notifyListeners();
        return false;
      }
    }

    _isLoading = true;
    notifyListeners();

    try {
      final bytes = await imageFile.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        _error = 'Could not decode image';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final size = AppConstants.inputSize;
      final resized = img.copyResize(decoded, width: size, height: size);

      // Float32 input [1, 224, 224, 3] normalized to [-1, 1]
      final input = List.generate(
        1,
            (_) => List.generate(
          size,
              (y) => List.generate(
            size,
                (x) {
              final p = resized.getPixel(x, y);
              return [
                (p.r.toDouble() / 127.5) - 1.0,
                (p.g.toDouble() / 127.5) - 1.0,
                (p.b.toDouble() / 127.5) - 1.0,
              ];
            },
          ),
        ),
      );

      final outputShape = _interpreter!.getOutputTensor(0).shape;
      final numClasses = outputShape.last;
      final output = List.generate(1, (_) => List.filled(numClasses, 0.0));

      _interpreter!.run(input, output);

      final scores = List<double>.from(output[0]);
      final probs = _softmax(scores);

      final pairs = <MapEntry<String, double>>[];
      for (int i = 0; i < probs.length && i < _labels.length; i++) {
        pairs.add(MapEntry(_labels[i], probs[i]));
      }
      pairs.sort((a, b) => b.value.compareTo(a.value));
      topK = pairs.take(5).toList();
      if (topK.isNotEmpty) {
        topLabel = topK.first.key;
        topConfidence = topK.first.value;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      _error = 'Inference failed: $e';
      debugPrint('$_error\n$st');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<double> _softmax(List<double> logits) {
    if (logits.isEmpty) return [];
    final sum = logits.fold<double>(0, (a, b) => a + b);
    if ((sum - 1.0).abs() < 0.05 && logits.every((v) => v >= 0 && v <= 1.01)) {
      return logits;
    }
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((x) => math.exp(x - maxLogit)).toList();
    final expSum = exps.fold<double>(0, (a, b) => a + b);
    return exps.map((e) => e / expSum).toList();
  }

  void clearResult() {
    topLabel = null;
    topConfidence = null;
    topK = [];
    lastImage = null;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }
}

