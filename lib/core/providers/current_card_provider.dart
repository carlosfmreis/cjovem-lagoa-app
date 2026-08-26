import 'package:flutter/material.dart';

class CurrentCardProvider with ChangeNotifier {
  Map<String, dynamic>? _data;

  Map<String, dynamic>? get data => _data;

  void set(Map<String, dynamic>? data) {
    _data = data;
    notifyListeners();
  }
}
