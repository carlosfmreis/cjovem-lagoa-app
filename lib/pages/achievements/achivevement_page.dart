import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/home_page.dart';
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/horizontal_margins.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/no_login_top_bar.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class AchievementPage extends StatefulWidget {
  final Map<String, dynamic> data;
  final int points;

  const AchievementPage({
    super.key,
    required this.data,
    required this.points,
  });

  @override
  State<AchievementPage> createState() => _AchievementPageState();
}

class _AchievementPageState extends State<AchievementPage> {
  final ApiClient _apiClient = ApiClient();

  BuildContext? _buildContext;
  bool _isLoading = false;
  String _pickUp = 'cml';
  num _points = 0;

  bool get _canExchange => _points >= (widget.data['points'] ?? 0);

  Future<void> _exchange() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _apiClient.post(endpoint: '$apiBaseUrl/points/exchange', data: {
          'offer': widget.data['id'],
          'place': _pickUp,
        });
        setState(() {
          _points -= widget.data['points'] ?? 0;
          _isLoading = false;
        });
        AppDialog.show(
          context: _buildContext!,
          title: 'O teu pedido foi efetuado com sucesso!',
          description:
              '\n\nForam descontados ${widget.data['points'] ?? 0} pontos\n\nPodes levantar o teu prémio no local escolhido a partir do dia "x" do mês "y"',
          action: 'Fechar',
          onAction: () {
            navigatorKey.currentState?.pop();
            navigatorKey.currentState?.pop(true);
          },
        );
      } on DioException catch (ex) {
        SnackbarUtils.showSnackbar(
          context: _buildContext!,
          message: ex.response?.data['message'] ?? 'Ocorreu um erro.',
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _points = widget.points;
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return Scaffold(
      backgroundColor: AppColors.green,
      appBar: NoLoginTopBar(
        color: AppColors.darkBlue,
        title: 'Conquista +',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Container(
                        height: 50 + topPadding,
                        color: AppColors.darkBlue,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: AspectRatio(
                          aspectRatio: 213 / 100,
                          child: Image.asset(
                            'assets/achievements2.png',
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 16,
                      right: 30,
                      left: 30,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        SizedBox(
                          width: 143,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 16,
                            children: [
                              Container(
                                width: 143,
                                height: 143,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                  image: DecorationImage(
                                    fit: BoxFit.cover,
                                    image: NetworkImage(
                                      '$storageBaseUrl/${widget.data['image']}',
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                widget.data['description'],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.body(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.data['name'],
                            style: AppTextStyle.body(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          spacing: 4,
                          children: [
                            Text(
                              widget.data['points'].toString(),
                              style: TextStyle(
                                fontSize: 37,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                            Text(
                              'Pontos',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const VSpace(space: 48),
              AppHorizontalMargins(
                child: Text(
                  'Onde pretendes levantar o brinde?',
                  style: AppTextStyle.body(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const VSpace(space: 16),
              AppHorizontalMargins(
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  spacing: 0,
                  children: [
                    Radio<String>(
                      value: 'cml',
                      groupValue: _pickUp,
                      // ignore: deprecated_member_use
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.white),
                      onChanged: (value) {
                        setState(() {
                          _pickUp = 'cml';
                        });
                      },
                    ),
                    Expanded(
                      child: Text(
                        'Câmara Muncicipal de Lagoa',
                        style: AppTextStyle.body(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const VSpace(space: 8),
              AppHorizontalMargins(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 0,
                  children: [
                    Radio<String>(
                      value: 'jf',
                      groupValue: _pickUp,
                      // ignore: deprecated_member_use
                      fillColor: MaterialStateColor.resolveWith(
                          (states) => Colors.white),
                      onChanged: (value) {
                        setState(() {
                          _pickUp = 'jf';
                        });
                      },
                    ),
                    Expanded(
                      child: Text(
                        'Na tua Junta de Freguesia',
                        style: AppTextStyle.body(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_canExchange) const VSpace(space: 24),
              if (_canExchange)
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _exchange();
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
                            size: 18,
                            color: Colors.white,
                          ),
                        const Text(
                          'Trocar',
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
            ],
          ),
        ),
      ),
    );
  }
}
