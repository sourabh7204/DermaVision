// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class TfLiteService {
  TfLiteService();

  Map<String, dynamic> predictionResults = {};

  late Interpreter _interpreter;

  Future<String> runInference({XFile? selectedImage}) async {
    try {
      predictionResults.clear();

      // Load your actual DermaVision model
      _interpreter = await Interpreter.fromAsset(
        'assets/model/dermavision_model.tflite',
      );

      // Load labels
      final labelsData = await rootBundle.loadString(
        'assets/model/labels.txt',
      );

      List<String> labels = labelsData
          .split('\n')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();

      if (selectedImage == null) {
        return 'No image selected.';
      }

      // Read image
      final bytes = await selectedImage.readAsBytes();

      img.Image? originalImage = img.decodeImage(bytes);

      if (originalImage == null) {
        return 'Failed to decode image';
      }

      // Resize image to model input size
      img.Image resizedImage = img.copyResize(
        originalImage,
        width: 224,
        height: 224,
      );

      // Create input tensor [1, 224, 224, 3]
      final inputBytes = Float32List(1 * 224 * 224 * 3);

      int pixelIndex = 0;

      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedImage.getPixel(x, y);

          // RGB values normalized to 0-1
          inputBytes[pixelIndex++] = pixel.r / 255.0;
          inputBytes[pixelIndex++] = pixel.g / 255.0;
          inputBytes[pixelIndex++] = pixel.b / 255.0;
        }
      }

      // Model has exactly 6 output classes
      final outputBuffer = List.filled(
        6,
        0.0,
      ).reshape([1, 6]);

      // Run model
      _interpreter.run(
        inputBytes.buffer,
        outputBuffer,
      );

      // Get model output.
      // IMPORTANT: the model's last layer already has a softmax activation,
      // so this output IS already a probability distribution (values sum to ~1).
      // Do NOT apply softmax again here - that was the bug that flattened
      // every result down to a fake ~20-30% "low confidence" no matter what.
      List<double> probabilities = List<double>.from(
        outputBuffer[0],
      );

      Map<String, double> resultMap = {};

      for (int i = 0; i < probabilities.length; i++) {
        if (i < labels.length) {
          resultMap[labels[i]] = probabilities[i];
        }
      }

      // Sort from highest confidence to lowest
      predictionResults = Map.fromEntries(
        resultMap.entries.toList()
          ..sort(
            (a, b) => b.value.compareTo(a.value),
          ),
      );

      return '$predictionResults';
    } catch (e) {
      return '$e';
    }
  }

  (String, double, String, Color) formatPrediction() {
    if (predictionResults.isEmpty) {
      return (
        'Unknown',
        0.0,
        'No prediction available',
        Colors.grey,
      );
    }

    final topPrediction = predictionResults.entries.first;

    final diseaseName = topPrediction.key;
    final confidence = topPrediction.value;

    String confidenceMessage;
    Color confidenceColor;

    if (confidence > 0.85) {
      confidenceMessage = 'High confidence';
      confidenceColor = Colors.green;
    } else if (confidence > 0.60) {
      confidenceMessage = 'Moderate confidence';
      confidenceColor = Colors.orange;
    } else {
      confidenceMessage = 'Low confidence - Consult a specialist';
      confidenceColor = Colors.red;
    }

    return (
      diseaseName,
      confidence,
      confidenceMessage,
      confidenceColor,
    );
  }

  void dispose() {
    _interpreter.close();
  }
}