import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/secure_storage.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({
    super.key,
  });

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final SecureStorage _secureStorage = SecureStorage();
  final ApiClient _client = ApiClient();

  BuildContext? _buildContext;

  bool _isLoading = true;
  bool _isRequesting = false;
  String _title = '';
  String _text = '';
  bool _accept = false;

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final Response response = await _client.get(
        endpoint: '/text-page',
        parameters: {
          'id': 6,
        },
      );
      setState(() {
        _title = response.data['title'];
        _text = response.data['text'];
        _isLoading = false;
      });
    } on DioException {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.white);
      Provider.of<CurrentTabProvider>(context, listen: false)
          .set(MainTabs.none);
      _load();
    });
  }

  @override
  void didUpdateWidget(covariant DeleteAccountPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  Widget _renderLoader() {
    return BasePage(
      backgroundColor: AppColors.darkBlue,
      withScroll: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Loader(
            size: 30,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _renderText() {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VSpace(space: 16),
        Text(
          _title,
          style: AppTextStyle.pageTitle(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 16),
        Text(
          _text,
          style: AppTextStyle.body(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 32),
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: _accept,
              activeColor: Colors.white,
              checkColor: AppColors.darkBlue,
              fillColor: WidgetStateColor.resolveWith((state) => Colors.white),
              onChanged: (value) {
                setState(() {
                  _accept = value ?? false;
                });
              },
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _accept = !_accept;
                  });
                },
                child: Text(
                  'Confirmo que li a informação acima e que pretendo eliminar a minha conta de forma definitiva.',
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
        const VSpace(space: 32),
        Center(
          child: ElevatedButton(
            onPressed: () {
              if (!_isRequesting && _accept) {
                setState(() async {
                  _isRequesting = true;
                  try {
                    await _client.post(
                      endpoint: '$apiBaseUrl/auth/delete',
                    );
                    await _secureStorage.clear();
                    setState(() {
                      _isRequesting = false;
                    });
                    SnackbarUtils.showSnackbar(
                      context: _buildContext!,
                      message: 'A sua conta foi removida com sucesso.',
                    );
                    navigatorKey.currentState?.pushNamedAndRemoveUntil(
                        RouteNames.login, (route) => false);
                  } on DioException catch (exception) {
                    setState(() {
                      _isRequesting = false;
                    });
                    SnackbarUtils.showSnackbar(
                      context: _buildContext!,
                      message: exception.response?.data['message'] ??
                          'Ocorreu um erro.',
                    );
                  }
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              maximumSize: const Size(208, 50),
              minimumSize: const Size(208, 50),
              padding: EdgeInsets.zero,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isRequesting)
                  const Loader(
                    size: 14,
                    color: Colors.white,
                  ),
                if (_isRequesting) const HSpace(space: 8),
                const Text(
                  'Confirmar',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const VSpace(space: 16),
        Center(
          child: TextButton(
            onPressed: () {
              if (!_isRequesting) {
                final PagesProvider pagesProvider =
                    Provider.of<PagesProvider>(context, listen: false);
                pagesProvider.set(AppPage.cardPage);
              }
            },
            style: TextButton.styleFrom(
              maximumSize: const Size(208, 50),
              minimumSize: const Size(208, 50),
              padding: EdgeInsets.zero,
            ),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const PageEnd(),
      ],
    );
  }

  Widget _renderContent() {
    return BasePage(
      backgroundColor: AppColors.darkBlue,
      child: _renderText(),
    );
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return _isLoading ? _renderLoader() : _renderContent();
  }
}
