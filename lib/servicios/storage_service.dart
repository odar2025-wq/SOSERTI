import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = Uuid();

  /// Sube una imagen a una ruta específica en Firebase Storage.
  /// Devuelve la URL de descarga de la imagen subida.
  Future<String> uploadImage(File image, String path) async {
    try {
      String imageId = _uuid.v4();
      String filePath = '$path/$imageId.jpg';

      UploadTask uploadTask = _storage.ref().child(filePath).putFile(image);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print("Error al subir la imagen a $path: $e");
      throw Exception('Error al subir la imagen.');
    }
  }

  /// Método específico para subir imágenes de perfil de usuario.
  Future<String> uploadProfileImage(File image, String userId) {
    return uploadImage(image, 'profile_images/$userId');
  }

  /// Método específico para subir imágenes de productos.
  Future<String> uploadProductImage(File image) {
    return uploadImage(image, 'product_images');
  }

  /// Elimina una imagen de Firebase Storage usando su URL de descarga.
  Future<void> deleteImage(String imageUrl) async {
    if (imageUrl.isEmpty) return;
    try {
      Reference photoRef = _storage.refFromURL(imageUrl);
      await photoRef.delete();
    } catch (e) {
      // Si el archivo no existe, Firebase lanza una excepción. La ignoramos.
      if (e is FirebaseException && e.code == 'object-not-found') {
        print('La imagen no existía en Storage, no se necesita eliminar.');
      } else {
        print("Error al eliminar la imagen: $e");
        // No relanzamos la excepción para no bloquear el flujo principal (ej. la eliminación de un producto)
      }
    }
  }
}
