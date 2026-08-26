import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_base_page.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_step3_page.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class NcStep2Page extends StatefulWidget {
  final RegisterData data;

  const NcStep2Page({
    super.key,
    required this.data,
  });

  @override
  State<NcStep2Page> createState() => _NcStep2PageState();
}

class _NcStep2PageState extends State<NcStep2Page> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = false;

  final Map<String, String> _fields = {
    'emergencyPhone': 'telemóvel',
    'cc': 'cartão de cidadão',
    'ccControl': 'cartão de cidadão',
    'nif': 'NIF',
  };

  String _formatDioErrors(Map<String, dynamic> errors) {
    final fields = errors.keys.map((key) => _fields[key] ?? key).join(', ');
    return 'Campos inválidos: $fields';
  }

  Future<void> _next() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState?.save();

      try {
        await _apiClient
            .post(endpoint: '$apiBaseUrl/auth/register/validate/cc-nif', data: {
          'emergencyPhone': widget.data.emergencyPhone,
          'cc': widget.data.cc,
          'ccControl': widget.data.ccControl,
          'nif': widget.data.nif,
        });
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NcStep3Page(
              data: widget.data,
            ),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      } on DioException catch (ex) {
        setState(() {
          _isLoading = false;
        });
        if (!mounted) return;
        SnackbarUtils.showSnackbar(
          context: context,
          message: ex.response?.statusCode == 422
              ? _formatDioErrors(ex.response?.data['errors'])
              : ex.response?.data['message'] ?? 'Dados inválidos.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return NcBasePage(
      onNextPressed: () => _next(),
      isLoading: _isLoading,
      children: [
        Text(
          '',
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
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputStyles.normalInputDecoration(
                    text: 'Contacto de Emergência*'),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                maxLength: 9,
                validator: (value) => Validators.isLengthValid(
                          length: 9,
                          value: value,
                        ) &&
                        Validators.isNumber(value)
                    ? null
                    : '',
                onSaved: (newValue) {
                  widget.data.emergencyPhone = newValue;
                },
              ),
              const VSpace(space: 16),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: InputStyles.normalInputDecoration(
                        text: 'Nº Cartão de Cidadão*',
                      ),
                      style: AppTextStyle.body(
                        color: Colors.black,
                      ),
                      maxLength: 8,
                      validator: (value) =>
                          Validators.isLengthValid(length: 8, value: value) &&
                                  Validators.isNumber(value)
                              ? null
                              : '',
                      onSaved: (newValue) {
                        widget.data.cc = newValue;
                      },
                    ),
                  ),
                  const HSpace(space: 12),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: InputStyles.normalInputDecoration(
                        text: '4 dígitos',
                      ),
                      style: AppTextStyle.body(
                        color: Colors.black,
                      ),
                      maxLength: 4,
                      validator: (value) => Validators.isLengthValid(
                        length: 4,
                        value: value,
                      )
                          ? null
                          : '',
                      onSaved: (newValue) {
                        widget.data.ccControl = newValue;
                      },
                    ),
                  ),
                ],
              ),
              const VSpace(space: 16),
              TextFormField(
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.send,
                decoration: InputStyles.normalInputDecoration(
                  text: 'Nº de Contribuinte*',
                ),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                maxLength: 9,
                validator: (value) => Validators.isLengthValid(
                          length: 9,
                          value: value,
                        ) &&
                        Validators.isNumber(value)
                    ? null
                    : '',
                onSaved: (newValue) {
                  widget.data.nif = newValue;
                },
                onFieldSubmitted: (value) {
                  _next();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
