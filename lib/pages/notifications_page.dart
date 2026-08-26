import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/announcements/announcement_page.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final List _notifications = [];
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  BuildContext? _context;

  Future<void> _load() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final Response response = await _apiClient.get(
        endpoint: '$apiBaseUrl/notifications/list',
      );
      _notifications.addAll(response.data);
      setState(() {
        _isLoading = false;
      });
    } on DioException {
      setState(() {
        _isLoading = true;
      });
      SnackbarUtils.showSnackbar(
        context: _context!,
        message: 'Ocorreu um erro.',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.colors);
      Provider.of<CurrentTabProvider>(context, listen: false)
          .set(MainTabs.none);
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    _context = context;
    return BasePage(
      backgroundColor: Colors.white,
      child: _isLoading
          ? Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                VSpace(space: 64),
                Loader(
                  size: 25,
                  color: AppColors.darkBlue,
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                const VSpace(space: 16),
                Text(
                  'Notificações',
                  style: AppTextStyle.pageTitle(
                    color: AppColors.textDarkGray,
                  ),
                ),
                /*Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Notificações',
                        style: AppTextStyle.pageTitle(
                          color: AppColors.textDarkGray,
                        ),
                      ),
                    ),
                    Switch(
                      value: _hasNotifications,
                      activeColor: AppColors.green,
                      onChanged: (isToEnable) {},
                    ),
                  ],
                ),*/
                ..._notifications.map(
                  (n) => GestureDetector(
                    onTap: () {
                      navigatorKey.currentState
                          ?.push(
                        MaterialPageRoute(
                          builder: (_) => AnnouncementPage(
                            data: n['data'],
                            notificationId: n['id'],
                          ),
                        ),
                      )
                          .then((_) {
                        setState(() {
                          n['read'] = 1;
                        });
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      height: 84,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderGray,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: n['read'] == 1
                                  ? AppColors.borderGray
                                  : AppColors.red,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  n['data']['title'].toString().toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDarkGray,
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  n['data']['description'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 19,
                                    color: AppColors.textDarkGray,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const PageEnd(),
              ],
            ),
    );
  }
}
