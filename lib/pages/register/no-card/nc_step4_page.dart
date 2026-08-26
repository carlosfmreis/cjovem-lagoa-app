import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/templates.dart';
import 'package:jovem_lagoa_app/core/data/text_pages.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_base_page.dart';
import 'package:jovem_lagoa_app/pages/text_page.dart';
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/no_login_top_bar.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:url_launcher/url_launcher.dart';

class NcStep4Page extends StatefulWidget {
  final RegisterData data;

  const NcStep4Page({
    super.key,
    required this.data,
  });

  @override
  State<NcStep4Page> createState() => _NcStep4PageState();
}

class _NcStep4PageState extends State<NcStep4Page> {
  final ApiClient _apiClient = ApiClient();

  Map _templates = {};
  bool _accept = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getTemplates();
  }

  final Map<String, String> _fields = {
    'name': 'nome',
    'address': 'morada',
    'door': 'porta',
    'postal': 'código postal',
    'birthdate': 'data de nascimento',
    'phone': 'telemóvel',
    'email': 'e-mail',
    'emergencyPhone': 'telemóvel',
    'cc': 'cartão de cidadão',
    'ccControl': 'cartão de cidadão',
    'nif': 'NIF',
    'photo': 'fotografia',
    'studentCard': 'digitaliação do cartão de estudante',
    'ccCard': 'digitaliação do cartão de cidadão',
    'parentAuthDoc': 'digitaliação da autorização do enc. de educação',
    'consentDoc': 'consentimento',
  };

  String _formatDioErrors(Map<String, dynamic> errors) {
    final fields = errors.keys.map((key) => _fields[key] ?? key).join(', ');
    return 'Campos inválidos: $fields';
  }

  Future<void> _finish() async {
    if (_accept && !_isLoading && widget.data.consentFile != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _apiClient.post(
          endpoint: '$apiBaseUrl/auth/register',
          data: FormData.fromMap({
            'name': widget.data.name,
            'address': widget.data.address,
            'door': widget.data.door,
            'postal': '${widget.data.postal1}-${widget.data.postal2}',
            'birthdate': widget.data.birthdate?.toIso8601String().split('T')[0],
            'phone': widget.data.phone,
            'email': widget.data.email,
            'emergencyPhone': widget.data.emergencyPhone,
            'cc': widget.data.cc,
            'ccControl': widget.data.ccControl,
            'nif': widget.data.nif,
            'photo': widget.data.photo == null
                ? null
                : await MultipartFile.fromFile(
                    widget.data.photo?.path ?? '',
                    filename: widget.data.photo?.name ?? '',
                  ),
            'studentCard': widget.data.studentCard == null
                ? null
                : await MultipartFile.fromFile(
                    widget.data.studentCard?.path ?? '',
                    filename: widget.data.studentCard?.name ?? '',
                  ),
            'ccCard': widget.data.ccFile == null
                ? null
                : await MultipartFile.fromFile(
                    widget.data.ccFile?.path ?? '',
                    filename: widget.data.ccFile?.name ?? '',
                  ),
            'parentAuthDoc': widget.data.authFile == null
                ? null
                : await MultipartFile.fromFile(
                    widget.data.authFile?.path ?? '',
                    filename: widget.data.authFile?.name ?? '',
                  ),
            'consentDoc': await MultipartFile.fromFile(
              widget.data.consentFile?.path ?? '',
              filename: widget.data.consentFile?.name ?? '',
            ),
          }),
        );
        if (!mounted) return;
        AppDialog.show(
          context: context,
          title: 'Registo efetuado com sucesso.',
          description:
              'Depois de validado, vais receber um e-mail com os dados de acesso.',
          action: 'Fechar',
          onAction: () {
            navigatorKey.currentState?.popUntil((route) => route.isFirst);
          },
        );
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

  void _openPage(TextPages textPage) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.darkBlue,
          appBar: NoLoginTopBar(
            color: AppColors.darkBlue,
          ),
          body: TextPage(
            page: textPage,
          ),
        ),
      ),
    );
  }

  _getTemplates() async {
    try {
      final Response response =
          await _apiClient.get(endpoint: '$apiBaseUrl/templates');
      final Map tpls = {
        for (var tpl in response.data)
          if (tpl['file'] != null &&
              (tpl['file'] as List).isNotEmpty &&
              tpl['file'][0]['download_link']?.toString().isNotEmpty == true)
            tpl['id']: '$storageBaseUrl/${tpl['file'][0]['download_link']}',
      };
      setState(() {
        _templates = tpls;
      });
    } on DioException {
      SnackbarUtils.showSnackbar(
        // ignore: use_build_context_synchronously
        context: context,
        message: 'Não foi possível extrair os documentos template.',
      );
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

  @override
  Widget build(BuildContext context) {
    return NcBasePage(
      children: [
        Wrap(
          direction: Axis.horizontal,
          children: [
            Text(
              'Digitalização do ',
              style: AppTextStyle.body(
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () {
                if (_templates.isNotEmpty) {
                  final String link = _templates[Templates.consent] ?? '';
                  if (link.isNotEmpty) _openLink(link);
                }
              },
              child: Text(
                'Documento de Consentimento',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
            Text(
              ' ou ',
              style: AppTextStyle.body(
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () {
                if (_templates.isNotEmpty) {
                  final String link =
                      _templates[Templates.under16Consent] ?? '';
                  if (link.isNotEmpty) _openLink(link);
                }
              },
              child: Text(
                'Documento de Consentimento menor de 16 anos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
        const VSpace(space: 8),
        ChooseFileButton(
          onFileSelected: (file) {
            setState(() {
              widget.data.consentFile = file;
            });
          },
        ),
        const VSpace(space: 16),
        Text(
          'Em conformidade com o nº2 do Artigo 5º da Lei nº7/2007, de 5 de fevereiro, ao submeter o Cartão de Cidadão, concorda que o mesmo seja utilizado exclusivamente para efeitos de identificação perante a Câmara Municipal de Lagoa.',
          style: TextStyle(
            fontSize: 19,
            height: 1.2,
            color: Colors.white,
          ),
        ),
        const VSpace(space: 16),
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: _accept,
              activeColor: Colors.white,
              checkColor: AppColors.darkBlue,
              fillColor: WidgetStateColor.resolveWith((state) => Colors.white),
              onChanged: (value) {
                setState(() {
                  _accept = value ?? false;
                });
              },
            ),
            Expanded(
              child: Wrap(
                direction: Axis.horizontal,
                children: [
                  Text(
                    'Li e concordo com os ',
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _openPage(TextPages.termsAndConditions);
                    },
                    child: Text(
                      'Termos e Condições',
                      style: TextStyle(
                        fontSize: 19,
                        height: 1.2,
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    ' e a ',
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _openPage(TextPages.privacyPolicy);
                    },
                    child: Text(
                      'Política de Privacidade',
                      style: TextStyle(
                        fontSize: 19,
                        height: 1.2,
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
        const VSpace(space: 32),
        Center(
          child: ElevatedButton(
            onPressed: () {
              _finish();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkBlue,
              maximumSize: const Size(170, 50),
              minimumSize: const Size(170, 50),
              padding: EdgeInsets.zero,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (_isLoading)
                  const Loader(
                    size: 14,
                    color: Colors.white,
                  ),
                Text(
                  'Concluir',
                  style: AppTextStyle.body(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
