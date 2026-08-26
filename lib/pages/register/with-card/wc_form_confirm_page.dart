import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/with-card/wc_base_page.dart';
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class WcFormConfirmPage extends StatefulWidget {
  final String card;
  final String email;
  final String code;

  const WcFormConfirmPage({
    super.key,
    required this.card,
    required this.email,
    required this.code,
  });

  @override
  State<WcFormConfirmPage> createState() => _WcFormPageState();
}

class _WcFormPageState extends State<WcFormConfirmPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _client = ApiClient();
  final TextEditingController _passwordCtrl = TextEditingController();

  BuildContext? _buildContext;

  bool _isLoading = false;
  String? _password;

  Future<void> _nextStep() async {
    if (!_isLoading && _formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState?.save();
      try {
        await _client.post(
          endpoint: '$apiBaseUrl/auth/activate/with-card/confirm',
          data: {
            'card': widget.card,
            'email': widget.email,
            'code': widget.code,
            'password': _password,
          },
        );
        setState(() {
          _isLoading = false;
        });
        AppDialog.show(
          context: _buildContext!,
          title: 'Parabéns!',
          description:
              'Já podes fazer Login e ter acesso às vantagens do teu cartão.',
          action: 'Login',
          onAction: () {
            navigatorKey.currentState?.pushNamedAndRemoveUntil(
              RouteNames.login,
              (_) => false,
            );
          },
        );
      } on DioException catch (exception) {
        setState(() {
          _isLoading = false;
        });
        SnackbarUtils.showSnackbar(
            context: _buildContext!,
            message: exception.response?.data['message']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;

    return WcBasePage(
      children: [
        Text(
          'Defina uma Password:',
          style: AppTextStyle.body(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 24),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _passwordCtrl,
                decoration: InputStyles.normalInputDecoration(
                  text: 'Password',
                ),
                textInputAction: TextInputAction.next,
                obscureText: true,
                validator: Validators.password,
                onSaved: (value) {
                  _password = value;
                },
              ),
              const VSpace(space: 16),
              TextFormField(
                decoration: InputStyles.normalInputDecoration(
                  text: 'Repetir Password',
                ),
                textInputAction: TextInputAction.go,
                obscureText: true,
                validator: (String? value) {
                  return Validators.password(value) == null
                      ? _passwordCtrl.text == value
                          ? null
                          : ''
                      : '';
                },
                onFieldSubmitted: (value) {
                  _nextStep();
                },
              ),
              const VSpace(space: 24),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    _nextStep();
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
                      if (_isLoading)
                        const Loader(
                          size: 14,
                          color: Colors.white,
                        ),
                      if (_isLoading) const HSpace(space: 8),
                      const Text(
                        'Concluir',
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
            ],
          ),
        ),
      ],
    );
  }
}
