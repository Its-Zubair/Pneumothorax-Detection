import 'package:flutter/material.dart';
import 'pages/analysis_page.dart';
import 'pages/about_page.dart';
import 'pages/user_guide_page.dart';
import 'services/tflite_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Try loading model immediately at start
  final tfliteService = TFLiteService();
  await tfliteService.loadModel();
  
  runApp(const PneumothoraxApp());
}

class PneumothoraxApp extends StatelessWidget {
  const PneumothoraxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pneumothorax Detection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: Colors.blue.shade300,
          secondary: Colors.orange.shade300,
          surface: Colors.grey.shade900,
        ),
        appBarTheme: AppBarTheme(backgroundColor: Colors.grey.shade900, elevation: 0),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Welcome to Pneumothorax',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // --- NEW IMAGE DISPLAY ---
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/xray_placeholder.png', // <--- Your Image Here
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 250,
                      color: Colors.grey.shade800,
                      child: const Center(child: Text("Image not found in assets folder", style: TextStyle(color: Colors.red))),
                    );
                  },
                ),
              ),
              // -------------------------

              const SizedBox(height: 32),
              const Text('Your analysis options', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalysisPage()));
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('X-ray upload'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 32),
              const Text('Additional features', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutPage())),
                      icon: const Icon(Icons.info_outline),
                      label: const Text('About'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserGuidePage())),
                      icon: const Icon(Icons.help_outline),
                      label: const Text('User guide'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}