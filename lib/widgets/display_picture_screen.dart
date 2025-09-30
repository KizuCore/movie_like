import 'dart:io';

import 'package:flutter/material.dart';

// Widget d'affichage de l'image
class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;

  const DisplayPictureScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Affichage de la photo')),
      // L'image est stockée en tant que fichier temporaire sur le smartphone
      body: Image.file(File(imagePath)),
    );
  }
}
