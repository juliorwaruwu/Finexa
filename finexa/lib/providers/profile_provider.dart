import 'dart:io';
import 'package:flutter/material.dart';
import 'package:finexa/models/profile_model.dart';
import 'package:finexa/services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileModel? profile;
  bool loading = false;

  Future<void> loadProfile(String uid) async {
    loading = true;
    notifyListeners();
    profile = await ProfileService.instance.getProfile(uid);
    loading = false;
    notifyListeners();
  }

  Future<void> saveProfile(String uid, ProfileModel data) async {
    await ProfileService.instance.saveProfile(uid, data);
    profile = data;
    notifyListeners();
  }

  Future<String> uploadPhotoAndGetUrl(String uid, File file) async {
    return await ProfileService.instance.uploadPhoto(uid, file);
  }

  Future<void> deleteProfile(String uid) async {
    await ProfileService.instance.deleteProfile(uid);
    profile = null;
    notifyListeners();
  }

  // Call this every time expenses change
  Future<void> updateSpentThisMonth(double total) async {
    if (profile == null) return;

    // Jika tidak berubah, jangan update
    if (profile!.spentThisMonth == total) return;

    profile = profile!.copyWith(spentThisMonth: total);

    await ProfileService.instance.saveProfile(profile!.id, profile!);

    notifyListeners();
  }
}
