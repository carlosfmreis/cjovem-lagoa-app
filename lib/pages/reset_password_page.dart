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
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/no_login_top_bar.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _client = ApiClient();

  bool _isLoading = false;
  BuildContext? _buildContext;
  String? _email;

  Future<void> _send() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState?.save();
      try {
        await _client.post(
          endpoint: '$apiBaseUrl/auth/recover-password',
          data: {
            'email': _email,
          },
        );
        AppDialog.show(
          context: _buildContext!,
          title: 'Foi enviado um e-mail.',
          description: 'Segue as instruções para repor a Password.',
          action: 'Fechar',
          onAction: () {
            navigatorKey.currentState?.pushNamedAndRemoveUntil(
              RouteNames.login,
              (_) => false,
            );
            setState(() {
              _isLoading = false;
            });
            _formKey.currentState?.reset();
          },
        );
      } on DioException catch (exception) {
        setState(() {
          _isLoading = false;
        });
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: exception.response?.data['message'] ?? 'Ocorreu um erro.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;

    return Scaffold(
      appBar: NoLoginTopBar(
        color: AppColors.red,
        title: 'Recuperar Password',
        isBlueIcon: true,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            color: AppColors.red,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.1,
                vertical: 30.0,
              ),
              child: Text(
                'Insere o endereço de e-mail para receberes um link para recuperares a tua Password.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: AppColors.darkBlue,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 30.0,
                  right: 30.0,
                  bottom: 16.0,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const VSpace(space: 40.0),
                        Text(
                          'Endereço de e-mail',
                          style: AppTextStyle.body(
                            color: Colors.white,
                          ),
                        ),
                        const VSpace(space: 16.0),
                        TextFormField(
                          decoration: InputStyles.normalInputDecoration(
                            text: 'E-mail',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.go,
                          validator: Validators.email,
                          onSaved: (value) {
                            _email = value;
                          },
                          onFieldSubmitted: (value) {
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
                              maximumSize: const Size(208, 50),
                              minimumSize: const Size(208, 50),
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
                                  'Repor Password',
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
