import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class SuggestionsPage extends StatefulWidget {
  const SuggestionsPage({super.key});

  @override
  State<SuggestionsPage> createState() => _SuggestionspageState();
}

class _SuggestionspageState extends State<SuggestionsPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _client = ApiClient();

  BuildContext? _buildContext;

  bool _isSending = false;
  String? _message;

  Future<void> submit() async {
    if (!_isSending && (_formKey.currentState?.validate() ?? false)) {
      setState(() {
        _isSending = true;
      });
      _formKey.currentState?.save();
      try {
        await _client.post(endpoint: '/suggestions', data: {
          'message': _message ?? '',
        });
        _formKey.currentState?.reset();
        setState(() {
          _isSending = false;
        });
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: 'A sua sugestão foi registada com sucesso.',
        );
      } on DioException {
        setState(() {
          _isSending = false;
        });
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: 'Ocorreu um erro ao enviar a sua sugestão.',
        );
      }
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
      withScroll: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const VSpace(space: 16),
            Text(
              'Sugestões',
              style: AppTextStyle.pageTitle(
                color: Colors.white,
              ),
            ),
            const VSpace(space: 16),
            Text(
              'Tens alguma sugestão ou ideia?',
              style: AppTextStyle.body(
                color: Colors.white,
              ),
            ),
            Text(
              'Partilha connosco.',
              style: AppTextStyle.body(
                color: Colors.white,
              ),
            ),
            const VSpace(space: 16),
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: TextFormField(
                maxLines: 8,
                style: AppTextStyle.body(color: Colors.black),
                decoration: InputDecoration(
                  hintText: 'Mensagem...',
                  hintStyle: AppTextStyle.body(
                    color: AppColors.lightGray,
                  ),
                  errorStyle: InputStyles.noErrorStyle,
                  filled: true,
                  fillColor: Colors.white,
                  border: InputStyles.normalInputBorder(color: Colors.black),
                  enabledBorder:
                      InputStyles.normalInputBorder(color: Colors.black),
                  focusedBorder:
                      InputStyles.normalInputBorder(color: Colors.black),
                  errorBorder:
                      InputStyles.normalInputBorder(color: AppColors.red),
                  focusedErrorBorder:
                      InputStyles.normalInputBorder(color: AppColors.red),
                ),
                validator: (value) {
                  final int length = value?.trim().length ?? 0;
                  return length > 2 && length < 5001 ? null : '';
                },
                onSaved: (newValue) {
                  _message = newValue;
                },
              ),
            ),
            const VSpace(space: 16),
            Center(
              child: SizedBox(
                width: 168,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    submit();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
