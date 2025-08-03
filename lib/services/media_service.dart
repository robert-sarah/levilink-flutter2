import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';

class MediaService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Upload d'image avec compression
  Future<String> uploadImage(File imageFile, String folder) async {
    try {
      // Compression de l'image
      final compressedImage = await _compressImage(imageFile);

      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
      final ref = _storage.ref().child('$folder/$fileName');

      final uploadTask = ref.putFile(compressedImage);
      final snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors de l\'upload de l\'image: $e';
    }
  }

  // Upload de vidéo avec compression
  Future<String> uploadVideo(File videoFile, String folder) async {
    try {
      // Compression de la vidéo
      final compressedVideo = await _compressVideo(videoFile);

      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${path.basename(videoFile.path)}';
      final ref = _storage.ref().child('$folder/$fileName');

      final uploadTask = ref.putFile(compressedVideo);
      final snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors de l\'upload de la vidéo: $e';
    }
  }

  // Upload de fichier audio
  Future<String> uploadAudio(File audioFile, String folder) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${path.basename(audioFile.path)}';
      final ref = _storage.ref().child('$folder/$fileName');

      final uploadTask = ref.putFile(audioFile);
      final snapshot = await uploadTask;

      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors de l\'upload de l\'audio: $e';
    }
  }

  // Sélectionner une image depuis la galerie
  Future<File?> pickImage({bool fromCamera = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      return image != null ? File(image.path) : null;
    } catch (e) {
      throw 'Erreur lors de la sélection d\'image: $e';
    }
  }

  // Sélectionner une vidéo
  Future<File?> pickVideo({bool fromCamera = false}) async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxDuration: const Duration(minutes: 10),
      );

      return video != null ? File(video.path) : null;
    } catch (e) {
      throw 'Erreur lors de la sélection de vidéo: $e';
    }
  }

  // Sélectionner plusieurs images
  Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      return images.map((image) => File(image.path)).toList();
    } catch (e) {
      throw 'Erreur lors de la sélection d\'images: $e';
    }
  }

  // Compression d'image
  Future<File> _compressImage(File imageFile) async {
    // Pour l'instant, on retourne le fichier original
    // Vous pouvez ajouter une vraie compression ici
    return imageFile;
  }

  // Compression de vidéo
  Future<File> _compressVideo(File videoFile) async {
    try {
      // Pour l'instant, on retourne le fichier original
      // Vous pouvez ajouter une vraie compression ici
      return videoFile;
    } catch (e) {
      debugPrint('Erreur de compression vidéo: $e');
      return videoFile;
    }
  }

  // Supprimer un fichier
  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du fichier: $e';
    }
  }

  // Obtenir la taille du fichier
  Future<int> getFileSize(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      final metadata = await ref.getMetadata();
      return metadata.size ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
