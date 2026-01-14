import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _interpreter;
  bool _isLoaded = false;

  bool get isModelLoaded => _isLoaded;

  Future<void> loadModel() async {
    try {
      print("🔍 Checking assets...");
      // 1. Force check if asset exists
      await rootBundle.load('assets/pneumothorax_densenet_weighted.tflite');
      
      // 2. Load it
      _interpreter = await Interpreter.fromAsset('assets/pneumothorax_densenet_weighted.tflite');
      _isLoaded = true;
      print("✅ Model Loaded Successfully!");
    } catch (e) {
      print("❌ Error loading model: $e");
      _isLoaded = false;
    }
  }

  /// SMART FILTER: Checks if image is likely an X-ray
  bool isLikelyChestXray(img.Image image) {
    // 1. Resize to speed up check (don't check every pixel of a 4k image)
    img.Image smallImg = img.copyResize(image, width: 50, height: 50);
    
    double colorVariance = 0;
    int totalPixels = 0;

    for (int y = 0; y < smallImg.height; y++) {
      for (int x = 0; x < smallImg.width; x++) {
        var pixel = smallImg.getPixel(x, y);
        
        // Get RGB channels
        num r = pixel.r;
        num g = pixel.g;
        num b = pixel.b;

        // X-rays are Grayscale. In grayscale, R ≈ G ≈ B.
        // If (Red - Green) is high, it's a color photo (NOT X-RAY).
        colorVariance += (r - g).abs() + (g - b).abs() + (b - r).abs();
        totalPixels++;
      }
    }

    double avgColorScore = colorVariance / totalPixels;
    print("🎨 Color Score: $avgColorScore (Lower is better)");

    // Threshold: < 15 means mostly gray (X-ray). > 15 means colorful (Selfie/Landscape).
    return avgColorScore < 15; 
  }

  Future<double> runInference(Uint8List imageBytes) async {
    if (!_isLoaded) await loadModel();
    if (!_isLoaded) throw Exception("Model failed to load. Restart app.");

    img.Image? originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) throw Exception('Could not decode image');

    // Resize to 224x224
    img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);

    // Normalize
    var inputBuffer = Float32List(1 * 224 * 224 * 3);
    final mean = [0.485, 0.456, 0.406];
    final std = [0.229, 0.224, 0.225];
    int pixelIndex = 0;
    
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        var pixel = resizedImage.getPixel(x, y);
        double r = pixel.r / 255.0;
        double g = pixel.g / 255.0;
        double b = pixel.b / 255.0;
        inputBuffer[pixelIndex++] = (r - mean[0]) / std[0];
        inputBuffer[pixelIndex++] = (g - mean[1]) / std[1];
        inputBuffer[pixelIndex++] = (b - mean[2]) / std[2];
      }
    }

    // Run
    var outputBuffer = List.filled(1 * 1, 0.0).reshape([1, 1]);
    var inputTensor = inputBuffer.reshape([1, 224, 224, 3]);
    _interpreter!.run(inputTensor, outputBuffer);
    
    return outputBuffer[0][0]; 
  }
  
  void dispose() {
    _interpreter?.close();
  }
}