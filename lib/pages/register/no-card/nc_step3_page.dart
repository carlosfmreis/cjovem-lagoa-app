import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/templates.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_base_page.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_step4_page.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:url_launcher/url_launcher.dart';

class NcStep3Page extends StatefulWidget {
  final RegisterData data;

  const NcStep3Page({
    super.key,
    required this.data,
  });

  @override
  State<NcStep3Page> createState() => _NcStep3PageState();
}

class _NcStep3PageState extends State<NcStep3Page> {
  final ApiClient _apiClient = ApiClient();

  Map _templates = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getTemplates();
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
      if (!mounted) return;
      SnackbarUtils.showSnackbar(
        context: context,
        message: 'Não foi possível abrir o documento.',
      );
    }
  }

  final Map<String, String> _fields = {
    'photo': 'fotografia',
    'studentCard': 'digitaliação do cartão de estudante',
    'ccCard': 'digitaliação do cartão de cidadão',
    'parentAuthDoc': 'digitaliação da autorização do enc. de educação',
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

      try {
        final Map<String, dynamic> data = {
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
        };
        await _apiClient.post(
          endpoint: '$apiBaseUrl/auth/register/validate/docs',
          data: FormData.fromMap(data),
        );
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NcStep4Page(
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
        SnackbarUtils.showSnackbar(
          // ignore: use_build_context_synchronously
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
          'Fotografia para aparecer no Cartão:',
          style: AppTextStyle.body(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 8),
        ChooseFileButton(
          onFileSelected: (file) {
            setState(() {
              widget.data.photo = file;
            });
          },
        ),
        const VSpace(space: 16),
        Text(
          'Digitalização de Cartão de Estudante:',
          style: AppTextStyle.body(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 8),
        ChooseFileButton(
          onFileSelected: (file) {
            setState(() {
              widget.data.studentCard = file;
            });
          },
        ),
        const VSpace(space: 16),
        Text(
          'Digitalização de Cartão de Cidadão do Jovem ou do Enc. de Educação (<18anos)',
          style: AppTextStyle.body(
            color: Colors.white,
          ),
        ),
        const VSpace(space: 8),
        ChooseFileButton(
          onFileSelected: (file) {
            setState(() {
              widget.data.ccFile = file;
            });
          },
        ),
        const VSpace(space: 16),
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
                  final String link = _templates[Templates.parentAuth] ?? '';
                  if (link.isNotEmpty) _openLink(link);
                }
              },
              child: Text(
                'Documento de Autorização',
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
              ' assinado pelo Enc. de Educação (<18anos)',
              style: AppTextStyle.body(
                color: Colors.white,
              ),
            ),
          ],
        ),
        const VSpace(space: 8),
        ChooseFileButton(
          onFileSelected: (file) {
            setState(() {
              widget.data.authFile = file;
            });
          },
        ),
      ],
    );
  }
}
