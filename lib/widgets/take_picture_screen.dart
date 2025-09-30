import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'display_picture_screen.dart';

// Page qui affiche un retour visuel de la caméra (preview)
class TakePictureScreen extends StatefulWidget {
  const TakePictureScreen({
    super.key,
    required this.camera,
  });

  final CameraDescription camera;

  @override
  TakePictureScreenState createState() => TakePictureScreenState();
}

class TakePictureScreenState extends State<TakePictureScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    // Crée le contrôleur de caméra
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
      enableAudio: false, // coupe audio, évite des permissions inutiles
    );

    // Initialisation du contrôleur
    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    // Libère la ressource caméra
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prendre une photo')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return CameraPreview(_controller);
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            // S'assure que la caméra est initialisée
            await _initializeControllerFuture;

            // Prend la photo dans un fichier temporaire interne au plugin
            final XFile xfile = await _controller.takePicture();

            // Choisit un répertoire temporaire de l'application (portable desktop/mobile)
            final tmpDir = await getTemporaryDirectory();

            // Construit un chemin cible stable où enregistrer la photo
            final targetPath = p.join(
              tmpDir.path,
              'photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
            );

            // Sauvegarde explicite dans le chemin cible
            await xfile.saveTo(targetPath);

            if (!mounted) return;

            // Navigue vers l'écran d'affichage avec le chemin final
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => DisplayPictureScreen(imagePath: targetPath),
              ),
            );
          } catch (e, st) {
            debugPrint('Erreur caméra: $e\n$st');
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Impossible de prendre la photo')),
            );
          }
        },
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
