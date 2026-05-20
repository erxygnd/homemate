import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadProfilePhoto({
    required String uid,
    required XFile file,
  }) {
    final extension = _extension(file.name);
    return _upload(
      path: 'users/$uid/profile.$extension',
      file: file,
      contentType: 'image/$extension',
    );
  }

  Future<String> uploadListingImage({
    required String listingId,
    required XFile file,
  }) {
    final extension = _extension(file.name);
    final id = DateTime.now().microsecondsSinceEpoch;
    return _upload(
      path: 'listings/$listingId/$id.$extension',
      file: file,
      contentType: 'image/$extension',
    );
  }

  Future<String> _upload({
    required String path,
    required XFile file,
    required String contentType,
  }) async {
    final ref = _storage.ref(path);
    final bytes = await file.readAsBytes();
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  String _extension(String name) {
    final parts = name.split('.');
    final raw = parts.length > 1 ? parts.last.toLowerCase() : 'jpg';
    if (raw == 'png' || raw == 'webp' || raw == 'jpeg') {
      return raw;
    }
    return 'jpg';
  }
}
