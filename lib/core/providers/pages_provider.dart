import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';

class PagesProvider with ChangeNotifier {
  AppPage _currentPage = AppPage.cardPage;

  AppPage get currentPage => _currentPage;

  void set(AppPage page) {
    if (currentPage != page) {
      _currentPage = page;
      notifyListeners();
    }
  }
}
