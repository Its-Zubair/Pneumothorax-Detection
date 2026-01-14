import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../services/tflite_service.dart';
import 'results_page.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  Uint8List? _selectedImage;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final imageBytes = await image.readAsBytes();
        setState(() {
          _selectedImage = imageBytes;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error picking image. Please try again.')),
      );
    }
  }

  Future<void> _detectPneumothorax() async {
    if (_selectedImage == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final tfliteService = TFLiteService();
      
      // 1. Ensure Model is Loaded
      if (!tfliteService.isModelLoaded) {
        await tfliteService.loadModel();
      }

      // 2. Decode Image for Checking
      final decodedImage = img.decodeImage(_selectedImage!);
      
      if (decodedImage != null) {
        // 3. CHECK: Is this an X-ray?
        bool isXray = tfliteService.isLikelyChestXray(decodedImage);
        
        if (!isXray) {
          if (!mounted) return;
          
          // --- 🛑 UPDATED ERROR MESSAGE HERE ---
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ X-ray not detected. Please upload an X-ray.'),
              backgroundColor: Colors.redAccent,
              duration: Duration(seconds: 4),
            ),
          );
          
          setState(() { _isLoading = false; });
          return; // STOP HERE
        }
      }

      // 4. Run AI Inference (Only if it passed the X-ray check)
      final confidenceScore = await tfliteService.runInference(_selectedImage!);

      String diagnosis;
      Color color;
      
      if (confidenceScore > 0.5) {
        diagnosis = 'PNEUMOTHORAX DETECTED';
        color = Colors.red;
      } else {
        diagnosis = 'No Pneumothorax Detected';
        color = Colors.green;
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsPage(
            diagnosis: diagnosis,
            color: color,
            confidenceScore: confidenceScore,
            analyzedImage: _selectedImage!,
          ),
        ),
      );

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('X-ray Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(_selectedImage!, fit: BoxFit.contain),
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 64, color: Colors.grey),
                              SizedBox(height: 12),
                              Text('Tap to Upload X-Ray', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _selectedImage != null && !_isLoading ? _detectPneumothorax : null,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Detect Pneumothorax'),
            ),
          ],
        ),
      ),
    );
  }
}