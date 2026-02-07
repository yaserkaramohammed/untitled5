import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  Future<String> uploadItemImage(File file, String uid) async {
    final ref = _storage
        .ref()
        .child("items/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg");
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadProfileImage(File file, String uid) async {
    final ref = _storage.ref().child("profiles/$uid.jpg");
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }
}
