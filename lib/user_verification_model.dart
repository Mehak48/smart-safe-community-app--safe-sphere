import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserVerificationModel extends ChangeNotifier {
  bool _isVerified = false;
  bool get isVerified => _isVerified;

  String? _name;
  String? _fatherName;
  String? _address;

  File? _profilePhoto;
  File? _cnicPhoto; // ✅ CNIC photo added

  String? get name => _name;
  String? get fatherName => _fatherName;
  String? get address => _address;
  File? get profilePhoto => _profilePhoto;
  File? get cnicPhoto => _cnicPhoto; // ✅ getter

  UserVerificationModel() {
    _loadVerification();
  }

  // 🔒 Private method
  Future<void> _loadVerification() async {
    final prefs = await SharedPreferences.getInstance();

    _isVerified = prefs.getBool('is_verified') ?? false;
    _name = prefs.getString('user_name');
    _fatherName = prefs.getString('father_name');
    _address = prefs.getString('user_address');

    final profilePath = prefs.getString('profile_photo_path');
    if (profilePath != null) {
      _profilePhoto = File(profilePath);
    }

    final cnicPath = prefs.getString('cnic_photo_path'); // ✅ load CNIC
    if (cnicPath != null) {
      _cnicPhoto = File(cnicPath);
    }

    notifyListeners();
  }

  // ✅ Public reload method
  Future<void> reloadVerification() async {
    await _loadVerification();
  }

  Future<void> verifyUser({
    required String userName,
    required String father,
    required String userAddress,
    required File photo,
    required File cnicPhoto, // ✅ CNIC photo required
  }) async {
    _isVerified = true;
    _name = userName;
    _fatherName = father;
    _address = userAddress;
    _profilePhoto = photo;
    _cnicPhoto = cnicPhoto;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_verified', true);
    await prefs.setString('user_name', userName);
    await prefs.setString('father_name', father);
    await prefs.setString('user_address', userAddress);
    await prefs.setString('profile_photo_path', photo.path);
    await prefs.setString('cnic_photo_path', cnicPhoto.path); // ✅ save CNIC

    notifyListeners();
  }

  // ✅ Existing resetVerification method
  Future<void> resetVerification() async {
    _isVerified = false;
    _name = null;
    _fatherName = null;
    _address = null;
    _profilePhoto = null;
    _cnicPhoto = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_verified');
    await prefs.remove('user_name');
    await prefs.remove('father_name');
    await prefs.remove('user_address');
    await prefs.remove('profile_photo_path');
    await prefs.remove('cnic_photo_path'); // ✅ remove CNIC

    notifyListeners();
  }

  // ✅ New clearData method for logout logic
  Future<void> clearData() async {
    await resetVerification();
  }
}
