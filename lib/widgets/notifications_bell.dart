import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:provider/provider.dart';

class NotificationsBell extends StatefulWidget {
  const NotificationsBell({super.key});

  @override
  State<NotificationsBell> createState() => _NotificationsBellState();
}

class _NotificationsBellState extends State<NotificationsBell> {
  late final PagesProvider _pagesProvider;
  late final Timer _timer;
  final ApiClient _apiClient = ApiClient();

  bool _hasUnreadNotifications = false;

  Future<void> _check() async {
    try {
      final Response response =
          await _apiClient.get(endpoint: '$apiBaseUrl/notifications/unread');
      setState(() {
        _hasUnreadNotifications = (response.data as int) > 0;
      });
      // ignore: empty_catches
    } on DioException {}
  }

  @override
  void initState() {
    super.initState();
    _check();
    _pagesProvider = Provider.of<PagesProvider>(context, listen: false);
    _timer = Timer.periodic(Duration(minutes: 1), (_) {
      _check();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: Consumer<TopBarThemeProvider>(
            builder: (context, provider, child) => Image.asset(
              'assets/icons/bell-filled.png',
              color: provider.currentTheme == TopBarThemes.white
                  ? Colors.white
                  : AppColors.iconsGray,
              width: 24,
            ),
          ),
          onPressed: () {
            _pagesProvider.set(AppPage.notificationsPage);
          },
        ),
        if (_hasUnreadNotifications)
          Positioned(
            top: 4,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
