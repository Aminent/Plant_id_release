import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

class FirebaseStorageHelper {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final Uuid _uuid = Uuid();

  /// Upload an image file to Firebase Storage
  /// Returns the download URL of the uploaded image
  static Future<String> uploadPlantImage(File imageFile) async {
    try {
      // Extension et nom de fichier unique
      final String fileExtension = path.extension(imageFile.path);
      final String fileName = '${_uuid.v4()}$fileExtension';

      // 🔐 Utilisateur courant
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("Utilisateur non connecté.");
      }

      // 📂 Répertoire sûr dans Firebase Storage
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('plant_images/${user.uid}/$fileName');

      // 📤 Upload du fichier
      final UploadTask uploadTask = storageRef.putFile(imageFile);
      final TaskSnapshot taskSnapshot = await uploadTask;

      // 🔗 URL de téléchargement
      return await taskSnapshot.ref.getDownloadURL();
    } catch (e) {
      throw e;
    }
  }

  /// Delete an image from Firebase Storage using its URL
  static Future<void> deleteImageByUrl(String imageUrl) async {
    final ref = _storage.refFromURL(imageUrl);
    await ref.delete();
  }

}