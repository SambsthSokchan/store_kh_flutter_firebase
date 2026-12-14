import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// Uploads and retrieves product photos, store KHQR images, and payment slips.
class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    final ref = _storage.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  Future<String> uploadProductPhoto({
    required String storeId,
    required String productId,
    required Uint8List bytes,
  }) {
    return uploadBytes(
      path: 'stores/$storeId/products/$productId.jpg',
      bytes: bytes,
    );
  }

  Future<String> uploadStoreKhqr({
    required String storeId,
    required Uint8List bytes,
  }) {
    return uploadBytes(
      path: 'stores/$storeId/khqr.jpg',
      bytes: bytes,
    );
  }

  Future<String> uploadPaymentSlip({
    required String storeId,
    required String orderId,
    required Uint8List bytes,
  }) {
    return uploadBytes(
      path: 'stores/$storeId/slips/$orderId.jpg',
      bytes: bytes,
    );
  }
}
