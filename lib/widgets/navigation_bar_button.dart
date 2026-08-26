import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/models/fatura.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/scanner_page.dart';
import 'package:jovem_lagoa_app/widgets/dialog.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:provider/provider.dart';

final ValueNotifier<bool> canUpdatePoints = ValueNotifier(false);

class NavigationBarButton extends StatefulWidget {
  final MainTabs tab;

  const NavigationBarButton({
    super.key,
    required this.tab,
  });

  @override
  State<NavigationBarButton> createState() => _NavigationBarButtonState();
}

class _NavigationBarButtonState extends State<NavigationBarButton> {
  late int _nif;
  BuildContext? _buildContext;

  AppPage _getAppPage(
      PagesProvider pagesProvider, CurrentTabProvider currentTabProvider) {
    switch (widget.tab) {
      case MainTabs.partners:
        return AppPage.partnersPage;
      case MainTabs.card:
        return AppPage.cardPage;
      case MainTabs.announcements:
        return AppPage.announcementsPage;
      case MainTabs.achievements:
        return AppPage.achievementsPage;
      case MainTabs.scanner:
        navigatorKey.currentState
            ?.push(
          MaterialPageRoute(
            builder: (_) => ScannerPage(),
          ),
        )
            .then((value) {
          if (value != null) {
            final Fatura fatura = value as Fatura;
            if (fatura.userNif != _nif) {
              AppDialog.show(
                context: _buildContext!,
                title: 'A fatura não lhe pertence.',
                action: 'Fechar',
                isError: true,
                onAction: () {
                  navigatorKey.currentState?.pop();
                },
              );
            } else {
              navigatorKey.currentState
                  ?.push(
                MaterialPageRoute(
                  builder: (_) => _LoadingPoints(fatura: fatura),
                ),
              )
                  .then((value) {
                if (value is String) {
                  AppDialog.show(
                    context: _buildContext!,
                    title: value,
                    action: 'Fechar',
                    isError: true,
                    onAction: () {
                      navigatorKey.currentState?.pop();
                    },
                  );
                } else {
                  AppDialog.show(
                    context: _buildContext!,
                    title: 'Leitura correta',
                    description: '\nRecebeste ${value['points']} pontos',
                    action: 'Fechar',
                    onAction: () {
                      canUpdatePoints.value = true;
                      navigatorKey.currentState?.pop();
                    },
                  );
                }
              });
            }
          }
        });
        pagesProvider.set(AppPage.achievementsPage);
        currentTabProvider.set(MainTabs.achievements);
        return AppPage.achievementsPage;
      default:
        return AppPage.suggestionsPage;
    }
  }

  AssetImage _renderAssetImage(CurrentTabProvider currentTabProvider) {
    String imageLocation = 'assets/icons/';

    switch (widget.tab) {
      case MainTabs.announcements:
        imageLocation += 'announcements';
      case MainTabs.card:
        imageLocation += 'card';
      case MainTabs.scanner:
        imageLocation += 'scanner';
      case MainTabs.achievements:
        imageLocation += 'achievements';
      case MainTabs.partners:
        imageLocation += 'users';
      case MainTabs.none:
        break;
    }

    if (currentTabProvider.currentTab == widget.tab &&
        currentTabProvider.currentTab != MainTabs.scanner) {
      imageLocation += '-filled';
    }

    return AssetImage('$imageLocation.png');
  }

  @override
  Widget build(BuildContext context) {
    final CurrentTabProvider currentTabProvider =
        Provider.of<CurrentTabProvider>(context, listen: false);
    final PagesProvider pagesProvider =
        Provider.of<PagesProvider>(context, listen: false);
    _nif = int.parse(
        Provider.of<CurrentCardProvider>(context, listen: false).data!['nif']);
    _buildContext = context;
    final bool isScanner = widget.tab == MainTabs.scanner;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isScanner ? 10 : 0,
      ),
      child: IconButton(
        onPressed: () {
          currentTabProvider.set(widget.tab);
          pagesProvider.set(_getAppPage(pagesProvider, currentTabProvider));
        },
        icon: Consumer<CurrentTabProvider>(
          builder: (context, provider, child) {
            return ImageIcon(
              _renderAssetImage(provider),
              color: Colors.white,
              size: isScanner ? 37 : 30,
            );
          },
        ),
      ),
    );
  }
}

class _LoadingPoints extends StatefulWidget {
  final Fatura fatura;

  const _LoadingPoints({
    required this.fatura,
  });

  @override
  State<_LoadingPoints> createState() => _LoadingPointsState();
}

class _LoadingPointsState extends State<_LoadingPoints> {
  final ApiClient _apiClient = ApiClient();

  _add() async {
    try {
      final Response response =
          await _apiClient.post(endpoint: '$apiBaseUrl/points/add', data: {
        'partner_nif': widget.fatura.partnerNif,
        'user_nif': widget.fatura.userNif,
        'ammount': widget.fatura.amount,
        'actud': widget.fatura.actud,
        'date': widget.fatura.date,
      });
      navigatorKey.currentState?.pop(response.data);
    } on DioException catch (ex) {
      navigatorKey.currentState
          ?.pop(ex.response?.data['message'] ?? 'Ocorreu um erro.');
    }
  }

  @override
  void initState() {
    super.initState();
    _add();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Container(
      width: size.width,
      height: size.height,
      color: AppColors.darkBlue.withAlpha((255.0 * 0.9).round()),
      child: Center(
        child: Loader(
          size: 30,
          color: Colors.white,
        ),
      ),
    );
  }
}
