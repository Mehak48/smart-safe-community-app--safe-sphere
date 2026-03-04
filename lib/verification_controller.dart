import 'package:flutter/material.dart';

class VerificationController extends ChangeNotifier {
  bool _isVerified = false;
  String _status = "Unverified";

  bool get isVerified => _isVerified;
  String get status => _status;

  void setPending() {
    _status = "Pending";
    notifyListeners();
  }

  void verifyUser() {
    _isVerified = true;
    _status = "Verified";
    notifyListeners();
  }

  void reset() {
    _isVerified = false;
    _status = "Unverified";
    notifyListeners();
  }
}
