import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/data/validators.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/inputs.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:provider/provider.dart';

class CardSettings extends StatefulWidget {
  const CardSettings({super.key});

  @override
  State<CardSettings> createState() => _CardSettingsState();
}

class _CardSettingsState extends State<CardSettings> {
  late final CurrentCardProvider _currentCardProvider;

  late Map<String, dynamic> _data;

  void _update() {
    setState(() {
      _data = _currentCardProvider.data!;
    });
  }

  @override
  void initState() {
    super.initState();
    _currentCardProvider =
        Provider.of<CurrentCardProvider>(context, listen: false);
    _data = _currentCardProvider.data!;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.veryLightGray,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            'Definições do teu cartão:',
            style: AppTextStyle.body(
              color: AppColors.textDarkGray,
              fontWeight: FontWeight.w500,
            ),
          ),
          _CardInfo(
            text: 'Alterar o nome',
            value: _data['name'],
            field: 'name',
            onUpdate: _update,
          ),
          _CardInfo(
            text: 'Alterar a password',
            value: '',
            field: 'password',
            onUpdate: _update,
          ),
          _CardInfo(
            text: 'Alterar o contacto',
            value: _data['phone'].toString(),
            field: 'phone',
            onUpdate: _update,
          ),
          _CardInfo(
            text: 'Alterar o contacto de emergência',
            value: _data['emergency_phone'].toString(),
            field: 'emergency_phone',
            onUpdate: _update,
          ),
          GestureDetector(
            onTap: () {
              final PagesProvider pagesProvider =
                  Provider.of<PagesProvider>(context, listen: false);
              pagesProvider.set(AppPage.deleteAccountPage);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 16,
              children: [
                Image.asset(
                  'assets/icons/card_person_red.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
                Expanded(
                  child: Text(
                    'Eliminar conta',
                    style: AppTextStyle.body(color: AppColors.red),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardInfo extends StatefulWidget {
  final String text;
  final String value;
  final String field;
  final Function onUpdate;

  const _CardInfo({
    required this.text,
    required this.value,
    required this.field,
    required this.onUpdate,
  });

  @override
  State<_CardInfo> createState() => _CardInfoState();
}

class _CardInfoState extends State<_CardInfo> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ApiClient _apiClient = ApiClient();
  late final CurrentCardProvider _currentCardProvider;

  bool _isEditing = false;
  bool _isSaving = false;

  String? _value = '';
  BuildContext? _buildContext;

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _isEditing = false;
        _isSaving = true;
      });
      try {
        await _apiClient.post(
          endpoint: '$apiBaseUrl/auth/update',
          data: {
            'field': widget.field,
            'value': _value,
          },
        );
        final data = _currentCardProvider.data;
        data?[widget.field] = _value;
        _currentCardProvider.set(data);
        setState(() {
          _isSaving = false;
          _isEditing = false;
        });
        widget.onUpdate();
      } on DioException catch (ex) {
        setState(() {
          _isSaving = false;
          _isEditing = false;
        });
        _formKey.currentState?.reset();
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message:
              'Ocorreu um erro ao ${widget.text.toLowerCase()}:/n${ex.response?.data['message']}',
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _currentCardProvider =
        Provider.of<CurrentCardProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 16,
      children: [
        Image.asset(
          'assets/icons/card_person.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
        ),
        Expanded(
          child: (!_isEditing && !_isSaving)
              ? Text(
                  widget.text,
                  style: AppTextStyle.body(color: AppColors.textGray),
                )
              : Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.always,
                  child: TextFormField(
                    initialValue: widget.value,
                    keyboardType: widget.field == 'emergency_phone' ||
                            widget.field == 'phone'
                        ? TextInputType.phone
                        : TextInputType.text,
                    textInputAction: TextInputAction.send,
                    obscureText: widget.field == 'password',
                    maxLength: widget.field == 'phone' ||
                            widget.field == 'emergency_phone'
                        ? 9
                        : null,
                    validator: (value) {
                      switch (widget.field) {
                        case 'name':
                          return Validators.isMinLengthValid(
                            length: 3,
                            value: value,
                          )
                              ? null
                              : '';
                        case 'password':
                          return Validators.password(value);
                        default:
                          return Validators.isNumber(value) &&
                                  Validators.isLengthValid(
                                    length: 9,
                                    value: value,
                                  )
                              ? null
                              : '';
                      }
                    },
                    style: AppTextStyle.body(
                      color: AppColors.textDarkGray,
                    ),
                    onSaved: (newValue) {
                      _value = newValue;
                    },
                    onFieldSubmitted: (value) {
                      _save();
                    },
                    decoration: InputDecoration(
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: 1,
                          color: AppColors.textDarkGray,
                        ),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: 1,
                          color: AppColors.textDarkGray,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: 1,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      helperStyle: InputStyles.noErrorStyle,
                      errorStyle: InputStyles.noErrorStyle,
                      errorBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          width: 1,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        if (!_isEditing && !_isSaving)
          GestureDetector(
            onTap: () {
              setState(() {
                _isEditing = true;
                _isSaving = false;
              });
            },
            child: Image.asset(
              'assets/icons/card_pencil.png',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        if (_isEditing && !_isSaving)
          GestureDetector(
            onTap: () {
              _save();
            },
            child: Image.asset(
              'assets/icons/card_check.png',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        if (!_isEditing && _isSaving)
          Loader(
            size: 24,
            color: AppColors.darkBlue,
          ),
      ],
    );
  }
}
