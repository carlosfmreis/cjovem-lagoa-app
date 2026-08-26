import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _client = ApiClient();

  BuildContext? _buildContext;

  bool _isSending = false;

  String? _message;
  String? _subject;

  Future<void> _send() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isSending = true;
      });
      _formKey.currentState?.save();
      try {
        await _client.post(
          endpoint: '$apiBaseUrl/contacts/send',
          data: {
            'subject': _subject,
            'message': _message,
          },
        );
        AppDialog.show(
          context: _buildContext!,
          title: 'Mensagem enviada.',
          action: 'Fechar',
          onAction: () {
            _formKey.currentState?.reset();
            navigatorKey.currentState?.pop();
          },
        );
      } on DioException catch (exception) {
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: exception.response?.data['message'] ?? '',
        );
      }
      setState(() {
        _isSending = false;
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
    });
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;

    return BasePage(
      backgroundColor: AppColors.darkBlue,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VSpace(space: 16),
          Text(
            'Contactos',
            style: AppTextStyle.pageTitle(
              color: Colors.white,
            ),
          ),
          const VSpace(space: 16),
          Text(
            'Fala connosco:',
            style: AppTextStyle.body(
              color: Colors.white,
            ),
          ),
          const VSpace(space: 16),
          Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  decoration: InputStyles.normalInputDecoration(
                    text: 'Assunto',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    return (value?.trim().length ?? 0) > 2 ? null : '';
                  },
                  onSaved: (value) {
                    _subject = value;
                  },
                ),
                const VSpace(space: 16),
                TextFormField(
                  decoration: InputStyles.normalInputDecoration(
                    text: 'Mensagem',
                  ),
                  textInputAction: TextInputAction.go,
                  maxLines: 8,
                  validator: (value) {
                    return (value?.trim().length ?? 0) > 2 ? null : '';
                  },
                  onSaved: (value) {
                    _message = value;
                  },
                  onFieldSubmitted: (_) {
                    _send();
                  },
                ),
                const VSpace(space: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _send();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.red,
                      maximumSize: const Size(170, 50),
                      minimumSize: const Size(170, 50),
                      padding: EdgeInsets.zero,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isSending)
                          const Loader(
                            size: 14,
                            color: Colors.white,
                          ),
                        if (_isSending) const HSpace(space: 8),
                        const Text(
                          'Enviar',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const PageEnd(),
        ],
      ),
    );
  }
}
