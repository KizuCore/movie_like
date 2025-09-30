import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:camera/camera.dart';
import 'pages/home_page.dart';
import 'widgets/user_list_page.dart';
import 'widgets/take_picture_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Charger les variables d'environnement
  await dotenv.load(fileName: ".env");

  // Récupérer les caméras disponibles
  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('⚠️ Erreur lors de l\'initialisation de la caméra : $e');
  }

  // Prendre la première caméra si dispo
  final firstCamera = cameras.isNotEmpty ? cameras.first : null;

  // Lancer l'application
  runApp(MoviesApp(camera: firstCamera));
}

class MoviesApp extends StatelessWidget {
  final CameraDescription? camera;

  const MoviesApp({super.key, this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movies Likes (OMDb)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/users': (context) => UserListPage(),
        '/camera': (context) {
          if (camera != null) {
            return TakePictureScreen(camera: camera!);
          } else {
            return const NoCameraPage();
          }
        },
      },
    );
  }
}

class NoCameraPage extends StatelessWidget {
  const NoCameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caméra indisponible')),
      body: const Center(
        child: Text(
          'Aucune caméra détectée sur cet appareil.',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
