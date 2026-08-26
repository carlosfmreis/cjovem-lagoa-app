import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/text_pages.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class TextPage extends StatefulWidget {
  final TextPages page;

  const TextPage({
    super.key,
    required this.page,
  });

  @override
  State<TextPage> createState() => _TextPageState();
}

class _TextPageState extends State<TextPage> {
  final ApiClient _client = ApiClient();

  bool _isLoading = true;
  String _title = '';
  String? _text;
  String? _photo;
  String? _doc;

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final Response response = await _client.get(
        endpoint: '/text-page',
        parameters: {
          'id': widget.page.id,
        },
      );
      setState(() {
        _title = response.data['title'];
        _text = response.data['text'];
        _photo = response.data['photo'];
        dynamic rawFile = response.data['file'];
        List? fileList;
        if (rawFile is List) {
          fileList = rawFile;
        } else if (rawFile is String && rawFile.startsWith('[')) {
          fileList = jsonDecode(rawFile) as List?;
        }
        if (fileList != null && fileList.isNotEmpty) {
          final firstFile = fileList.first;
          final String? link = firstFile['download_link'];
          if (link != null && link.isNotEmpty) {
            _doc = '$storageBaseUrl/$link';
          } else {
            _doc = null;
          }
        } else {
          _doc = null;
        }
        _isLoading = false;
      });
    } on DioException {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _openLink(String link) async {
    final Uri uri = Uri.parse(link);
    try {
      await launchUrl(uri);
    } on Exception {
      SnackbarUtils.showSnackbar(
        // ignore: use_build_context_synchronously
        context: context,
        message: 'Não foi possível abrir o documento.',
      );
    }
  }

  bool get _isPresidentMessage => widget.page == TextPages.presidentMessage;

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
  void didUpdateWidget(covariant TextPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  Widget _renderLoader() {
    return BasePage(
      backgroundColor: _isPresidentMessage ? Colors.white : AppColors.darkBlue,
      withScroll: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Loader(
            size: 30,
            color: _isPresidentMessage ? AppColors.darkBlue : Colors.white,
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
            color: _isPresidentMessage ? AppColors.textDarkGray : Colors.white,
          ),
        ),
        if (_text != null) const VSpace(space: 16),
        if (_text != null)
          Html(
            data: _text,
            style: {
              '*': Style(
                color:
                    _isPresidentMessage ? AppColors.textDarkGray : Colors.white,
              ),
              'body': Style(
                margin: Margins.all(0),
                padding: HtmlPaddings.all(0),
              ),
            },
          ),
        if (_doc != null) const VSpace(space: 16),
        if (_doc != null)
          Center(
            child: ElevatedButton(
              onPressed: () {
                _openLink(_doc ?? '');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                padding: EdgeInsets.symmetric(vertical: 7, horizontal: 15),
              ),
              child: const Text(
                'Consultar',
                style: TextStyle(
                  fontSize: 16,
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
    return _isPresidentMessage
        ? Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  ClipPath(
                    clipper: _RoundedBottomClipper(),
                    child: Container(
                      color: AppColors.red,
                      height: 300,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Image.network(
                          '$storageBaseUrl/$_photo',
                          width: 230,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * 0.1,
                    ),
                    child: _renderText(),
                  ),
                ),
              ),
            ],
          )
        : BasePage(
            backgroundColor: AppColors.darkBlue,
            child: _renderText(),
          );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading ? _renderLoader() : _renderContent();
  }
}

class _RoundedBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 50,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }
}
