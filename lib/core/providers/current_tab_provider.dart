import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';

class CurrentTabProvider with ChangeNotifier {
  MainTabs _currentTab = MainTabs.card;

  MainTabs get currentTab => _currentTab;

  void set(MainTabs tab) {
    if (_currentTab != tab) {
      _currentTab = tab;
      notifyListeners();
    }
  }
}
