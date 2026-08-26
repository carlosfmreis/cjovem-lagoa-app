import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/secure_storage.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _apiClient = ApiClient();
  final SecureStorage _secureStorage = SecureStorage();

  CurrentCardProvider? _currentCardProvider;
  BuildContext? _buildContext;

  String? _card;
  String? _password;

  bool _isLoading = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _currentCardProvider =
        Provider.of<CurrentCardProvider>(context, listen: false);
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final String? token = await _secureStorage.get('token');
    if (token != null) {
      try {
        final Response response = await _apiClient.post(
          endpoint: '/auth/refresh',
        );
        await _secureStorage.write('token', response.data['token']);
        _currentCardProvider?.set(response.data['card']);
        navigatorKey.currentState?.pushReplacementNamed(RouteNames.home);
      } on DioException {
        setState(() {
          _isChecking = false;
        });
      }
    } else {
      setState(() {
        _isChecking = false;
      });
    }
  }

  Future<void> _login() async {
    if (!_isLoading) {
      if (_formKey.currentState?.validate() ?? false) {
        setState(() {
          _isLoading = true;
        });
        _formKey.currentState?.save();
        try {
          final Response response = await _apiClient.post(
            endpoint: '/auth/login',
            data: {
              'card': _card,
              'password': _password,
            },
          );
          await _secureStorage.write('token', response.data['token']);
          _currentCardProvider?.set(response.data['card']);
          navigatorKey.currentState?.pushReplacementNamed(RouteNames.home);
        } on DioException catch (exception) {
          setState(() {
            _isLoading = false;
          });
          SnackbarUtils.showSnackbar(
            context: _buildContext!,
            message: exception.response?.data['message'] ??
                'Credenciais incorretas.',
          );
        }
      } else {
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: 'Credenciais incorretas.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return Scaffold(
      body: Container(
        color: AppColors.red,
        child: SafeArea(
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const VSpace(space: 16),
                    Image.asset(
                      'assets/app-bar-logo-white.png',
                      width: 200,
                    ),
                    const VSpace(
                      space: 32,
                    ),
                    const Text(
                      'Bem-Vindo/a!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const VSpace(
                      space: 16,
                    ),
                    if (_isChecking)
                      const SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    if (!_isChecking)
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.8,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                style: InputStyles.loginTextStyle,
                                cursorColor: Colors.white,
                                cursorErrorColor: Colors.white,
                                keyboardType:
                                    const TextInputType.numberWithOptions(),
                                decoration: InputStyles.loginDecoration(
                                  text: 'Número do cartão',
                                ),
                                validator: Validators.cardNumber,
                                onSaved: (value) {
                                  _card = value;
                                },
                              ),
                              TextFormField(
                                obscureText: true,
                                style: InputStyles.loginTextStyle,
                                cursorColor: Colors.white,
                                cursorErrorColor: Colors.white,
                                decoration: InputStyles.loginDecoration(
                                  text: 'Password',
                                ),
                                validator: Validators.password,
                                onSaved: (value) {
                                  _password = value;
                                },
                                onFieldSubmitted: (String? value) {
                                  _login();
                                },
                                textInputAction: TextInputAction.go,
                              ),
                              const VSpace(
                                space: 32,
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  minimumSize: const Size(double.maxFinite, 50),
                                  maximumSize: const Size(double.maxFinite, 50),
                                ),
                                onPressed: () {
                                  _login();
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    if (_isLoading)
                                      const Loader(
                                        size: 16,
                                        color: Colors.black,
                                      ),
                                    if (_isLoading) const HSpace(space: 8),
                                    const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const VSpace(space: 16),
                              GestureDetector(
                                onTap: () {
                                  navigatorKey.currentState
                                      ?.pushNamed(RouteNames.resetPassword);
                                },
                                child: Text(
                                  'Não te lembras da Password?',
                                  style: AppTextStyle.body(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const VSpace(space: 32),
                              Text(
                                'Ainda não tens conta?',
                                style: AppTextStyle.body(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const VSpace(space: 16),
                              ElevatedButton(
                                onPressed: () {
                                  navigatorKey.currentState
                                      ?.pushNamed(RouteNames.register);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.darkBlue,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(168, 50),
                                  maximumSize: const Size(168, 50),
                                ),
                                child: const Text(
                                  'Registar',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const VSpace(space: 16),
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
    );
  }
}
