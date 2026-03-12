import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:finexa/models/profile_model.dart';

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  Future<ProfileModel?> getProfile(String uid) async {
    final doc = await _db.collection('profiles').doc(uid).get();
    if (!doc.exists) return null;
    return ProfileModel.fromDoc(doc);
  }

  Future<void> saveProfile(String uid, ProfileModel data) async {
    await _db.collection('profiles').doc(uid).set(
      data.toMap(),
      SetOptions(merge: true),
    );
  }

  Future<String> uploadPhoto(String uid, File file) async {
    final ref = _storage.ref().child('profile_photos/$uid.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> deleteProfile(String uid) async {
    await _db.collection('profiles').doc(uid).delete();
    try {
      await _storage.ref().child('profile_photos/$uid.jpg').delete();
    } catch (_) {}
  }
}
