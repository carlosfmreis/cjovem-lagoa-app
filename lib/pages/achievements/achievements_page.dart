import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/achievements/achivevement_page.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/navigation_bar_button.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  final ApiClient _apiClient = ApiClient();

  BuildContext? _buildContext;
  Map<String, dynamic>? _data;

  Future<void> _load() async {
    try {
      final Response response =
          await _apiClient.get(endpoint: '$apiBaseUrl/offers');
      setState(() {
        _data = response.data;
      });
    } on DioException {
      SnackbarUtils.showSnackbar(
        context: _buildContext!,
        message: 'Ocorreu um erro.',
      );
    }
  }

  int get _points => int.tryParse(_data?['points'].toString() ?? '') ?? 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.white);
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return ValueListenableBuilder(
      valueListenable: canUpdatePoints,
      builder: (context, canUpdate, child) {
        if (canUpdate) {
          canUpdatePoints.value = false;
          _load();
        }
        return BasePage(
          backgroundColor: AppColors.darkBlue,
          withPadding: false,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.only(
                      bottom: 100,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.maxFinite,
                          height: 16,
                          color: AppColors.darkBlue,
                        ),
                        SizedBox(
                          width: double.maxFinite,
                          child: AspectRatio(
                            aspectRatio: 283 / 100,
                            child: Image.asset(
                              'assets/achievements.png',
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 30,
                    child: Text(
                      'Conquista +',
                      style: AppTextStyle.pageTitle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 5,
                    left: MediaQuery.of(context).size.width / 2 - 95,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withAlpha((255 * 0.15).toInt()),
                                spreadRadius: 0,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                _points.toString(),
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontSize: 50,
                                  fontWeight: FontWeight.w600,
                                  height: 1,
                                ),
                              ),
                              Text(
                                'Pontos',
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 165,
                          height: 165,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _points == 0
                                  ? AppColors.noPointsColor
                                  : AppColors.green,
                              width: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.only(
                  left: 30.0,
                  right: 30.0,
                  top: 11,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'Já acumulaste $_points Pontos!',
                        textAlign: TextAlign.center,
                        style: AppTextStyle.pageTitle(
                          color: AppColors.textDarkGray,
                        ),
                      ),
                    ),
                    Center(
                      child: SizedBox(
                        width: 297,
                        child: Text(
                          'Vê o nosso catálogo e troca os pontos por brindes',
                          textAlign: TextAlign.center,
                          style: AppTextStyle.body(
                            color: AppColors.textDarkGray,
                          ),
                        ),
                      ),
                    ),
                    const VSpace(space: 32),
                    Text(
                      'Catálogo de Brindes e Prémios',
                      style: AppTextStyle.pageTitle(
                        color: AppColors.red,
                      ),
                    ),
                    const VSpace(space: 16),
                    ...(_data?['offers'] ?? List.empty()).map(
                      (offer) => GestureDetector(
                        onTap: () {
                          navigatorKey.currentState
                              ?.push(
                            MaterialPageRoute(
                              builder: (_) => AchievementPage(
                                data: offer,
                                points: _points,
                              ),
                            ),
                          )
                              .then((hasExchanged) {
                            if (hasExchanged == true) {
                              setState(() {
                                _data?['points'] -= offer['points'];
                              });
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Container(
                                width: 143,
                                height: 143,
                                decoration: BoxDecoration(
                                  color: AppColors.veryLightGray,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(15),
                                    bottomLeft: Radius.circular(15),
                                  ),
                                  image: DecorationImage(
                                    fit: BoxFit.cover,
                                    image: NetworkImage(
                                      '$storageBaseUrl/${offer['image']}',
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 143,
                                  padding: const EdgeInsets.only(
                                    left: 16,
                                    right: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.veryLightGray,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        offer['name'],
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w500,
                                          height: 1.2,
                                          color: AppColors.textDarkGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 143,
                                padding: const EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.veryLightGray,
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(15),
                                    bottomRight: Radius.circular(15),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  spacing: 4,
                                  children: [
                                    Text(
                                      '${offer['points']}',
                                      style: TextStyle(
                                        fontSize: 37,
                                        fontWeight: FontWeight.w600,
                                        height: 1.2,
                                        color: AppColors.red,
                                      ),
                                    ),
                                    Text(
                                      'Pontos',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        height: 1.2,
                                        color: AppColors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const PageEnd(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
