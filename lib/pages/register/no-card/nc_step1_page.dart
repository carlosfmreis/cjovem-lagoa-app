import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_base_page.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_step2_page.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class NcStep1Page extends StatefulWidget {
  final RegisterData _data = RegisterData();

  NcStep1Page({super.key});

  @override
  State<NcStep1Page> createState() => _NcStep1PageState();
}

class _NcStep1PageState extends State<NcStep1Page> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = false;

  final Map<String, String> _fields = {
    'name': 'nome',
    'address': 'morada',
    'door': 'porta',
    'postal': 'código postal',
    'birthdate': 'data de nascimento',
    'phone': 'telemóvel',
    'email': 'e-mail',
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
        await _apiClient.post(
            endpoint: '$apiBaseUrl/auth/register/validate/email-phone',
            data: {
              'name': widget._data.name,
              'address': widget._data.address,
              'door': widget._data.door,
              'postal': '${widget._data.postal1}-${widget._data.postal2}',
              'birthdate':
                  widget._data.birthdate?.toIso8601String().split('T')[0],
              'phone': widget._data.phone,
              'email': widget._data.email,
            });
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NcStep2Page(
              data: widget._data,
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget._data.birthdate ??
          DateTime.now().subtract(const Duration(days: 1)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 120)),
      lastDate: DateTime.now().subtract(const Duration(days: 1)),
    );

    if (picked != null) {
      widget._data.birthdate = picked;
      _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NcBasePage(
      onNextPressed: () => _next(),
      isLoading: _isLoading,
      children: [
        Text(
          'Preenche o formulário.',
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
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                decoration:
                    InputStyles.normalInputDecoration(text: 'Nome completo*'),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                validator: (value) => Validators.isMinLengthValid(
                            length: 3, value: value) &&
                        Validators.isMaxLengthValid(length: 255, value: value)
                    ? null
                    : '',
                onSaved: (newValue) {
                  widget._data.name = newValue;
                },
              ),
              const VSpace(space: 16),
              TextFormField(
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                decoration:
                    InputStyles.normalInputDecoration(text: 'Morada completa*'),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                validator: (value) => Validators.isMinLengthValid(
                            length: 3, value: value) &&
                        Validators.isMaxLengthValid(length: 65535, value: value)
                    ? null
                    : '',
                onSaved: (newValue) {
                  widget._data.address = newValue;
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
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration:
                          InputStyles.normalInputDecoration(text: 'Nº Porta*'),
                      style: AppTextStyle.body(
                        color: Colors.black,
                      ),
                      validator: (value) =>
                          Validators.isMinLengthValid(length: 1, value: value)
                              ? null
                              : '',
                      onSaved: (newValue) {
                        widget._data.door = newValue;
                      },
                    ),
                  ),
                  const HSpace(space: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: InputStyles.normalInputDecoration(
                          text: 'Cód.Postal*'),
                      style: AppTextStyle.body(
                        color: Colors.black,
                      ),
                      maxLength: 4,
                      validator: (value) => Validators.isLengthValid(
                                length: 4,
                                value: value,
                              ) &&
                              Validators.isNumber(value)
                          ? null
                          : '',
                      onSaved: (newValue) {
                        widget._data.postal1 = newValue;
                      },
                    ),
                  ),
                  const HSpace(space: 4),
                  Text(
                    '-',
                    style: AppTextStyle.body(color: Colors.white),
                  ),
                  const HSpace(space: 4),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: InputStyles.normalInputDecoration(text: ''),
                      maxLength: 3,
                      style: AppTextStyle.body(
                        color: Colors.black,
                      ),
                      validator: (value) => Validators.isLengthValid(
                                length: 3,
                                value: value,
                              ) &&
                              Validators.isNumber(value)
                          ? null
                          : '',
                      onSaved: (newValue) {
                        widget._data.postal2 = newValue;
                      },
                    ),
                  ),
                ],
              ),
              const VSpace(space: 16),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
                decoration: InputStyles.normalInputDecoration(
                    text: 'Data de nascimento*'),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                validator: (value) => value != null ? null : '',
                onTap: () => _selectDate(context),
              ),
              const VSpace(space: 16),
              TextFormField(
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration:
                    InputStyles.normalInputDecoration(text: 'Nº de Telemóvel*'),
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
                  widget._data.phone = newValue;
                },
              ),
              const VSpace(space: 16),
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                decoration: InputStyles.normalInputDecoration(
                    text: 'Endereço de e-mail*'),
                style: AppTextStyle.body(
                  color: Colors.black,
                ),
                validator: Validators.email,
                onSaved: (newValue) {
                  widget._data.email = newValue;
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
