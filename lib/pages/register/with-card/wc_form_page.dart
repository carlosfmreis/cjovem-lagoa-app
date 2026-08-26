import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/with-card/wc_base_page.dart';
import 'package:jovem_lagoa_app/pages/register/with-card/wc_form_check_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class WcFormPage extends StatefulWidget {
  const WcFormPage({super.key});

  @override
  State<WcFormPage> createState() => _WcFormPageState();
}

class _WcFormPageState extends State<WcFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _client = ApiClient();

  BuildContext? _buildContext;

  bool _isLoading = false;
  String? _card;
  String? _email;

  Future<void> _nextStep() async {
    if (!_isLoading && _formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState?.save();
      try {
        await _client.post(
          endpoint: '$apiBaseUrl/auth/activate/with-card',
          data: {
            'card': _card,
            'email': _email,
          },
        );
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => WcFormCheckPage(
              card: _card ?? '',
              email: _email ?? '',
            ),
          ),
        );
        setState(() {
          _isLoading = false;
        });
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
          'Insere o número do teu cartão e o teu e-mail.',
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
                decoration: InputStyles.normalInputDecoration(
                  text: 'Número do cartão*',
                ),
                keyboardType: const TextInputType.numberWithOptions(),
                textInputAction: TextInputAction.next,
                validator: Validators.cardNumber,
                onSaved: (value) {
                  _card = value;
                },
              ),
              const VSpace(space: 16),
              TextFormField(
                decoration: InputStyles.normalInputDecoration(
                  text: 'E-mail*',
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.go,
                validator: Validators.email,
                onSaved: (value) {
                  _email = value;
                },
                onFieldSubmitted: (value) {
                  _nextStep();
                },
              ),
              const VSpace(space: 24),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      _nextStep();
                    },
                    child: Container(
                      width: 63,
                      height: 63,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.red,
                      ),
                      child: Center(
                        child: _isLoading
                            ? const Loader(size: 25, color: Colors.white)
                            : Image.asset(
                                'assets/icons/right-arrow.png',
                                width: 25,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
