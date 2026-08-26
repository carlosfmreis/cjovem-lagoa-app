import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/string_utils.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/pages/card/card_details.dart';
import 'package:jovem_lagoa_app/pages/card/card_history.dart';
import 'package:jovem_lagoa_app/pages/card/card_settings.dart';
import 'package:jovem_lagoa_app/pages/home_page.dart';
import 'package:jovem_lagoa_app/widgets/horizontal_margins.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class CardPage extends StatefulWidget {
  const CardPage({super.key});

  @override
  State<CardPage> createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  final double _topPadding = topPadding;

  Map<String, dynamic>? _data;

  Tabs _currentTab = Tabs.details;

  String geticon(Tabs tab) {
    switch (tab) {
      case Tabs.details:
        return 'eye';
      case Tabs.history:
        return 'timesheet';
      case Tabs.settings:
        return 'gear';
    }
  }

  Widget _renderTab() {
    switch (_currentTab) {
      case Tabs.details:
        return const CardDetails();
      case Tabs.history:
        return const CardHistory();
      case Tabs.settings:
        return const CardSettings();
    }
  }

  String getTabText(Tabs tab) {
    switch (tab) {
      case Tabs.details:
        return 'Detalhes';
      case Tabs.history:
        return 'Histórico';
      case Tabs.settings:
        return 'Definições';
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.white);
    });
    _data = Provider.of<CurrentCardProvider>(context, listen: false).data;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return BasePage(
      backgroundColor: AppColors.red,
      withPadding: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: screenSize.width,
            height: 252 + _topPadding,
            color: AppColors.red,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  top: 16,
                  left: MediaQuery.of(context).size.width * 0.1,
                  right: MediaQuery.of(context).size.width * 0.1,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Consumer<CurrentCardProvider>(
                          builder: (context, provider, child) => Text(
                            'Olá, ${StringUtils.firstAndLastName(provider.data?['name'])}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        )
                      ],
                    ),
                    const VSpace(space: 16),
                    Container(
                      width: 344,
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withAlpha((255.0 * 0.39).round()),
                            spreadRadius: 0,
                            blurRadius: 10,
                            offset: Offset(3, 3),
                          )
                        ],
                      ),
                      child: Stack(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              const HSpace(space: 15),
                              Expanded(
                                child: Image.asset(
                                  'assets/card-scheme.png',
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            right: 30,
                            top: 30,
                            child: _data?['photo'] != null &&
                                    _data?['photo'].isNotEmpty
                                ? Image.network(
                                    '$storageBaseUrl/${_data?['photo']}',
                                    width: 97,
                                    height: 97,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    'assets/default-photo.jpg',
                                    width: 97,
                                    height: 97,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Positioned(
                            left: 20,
                            bottom: 24,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _data?['name'],
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'N°: ${_data?['number']}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'Val: ${DateFormat('dd.MM.yyyy').format(DateTime.parse(_data?['valid_until']))}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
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
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.1,
              vertical: 24,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 0,
              children: Tabs.values
                  .map((tab) => GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentTab = tab;
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 51,
                              height: 51,
                              decoration: BoxDecoration(
                                color: _currentTab == tab
                                    ? AppColors.green
                                    : AppColors.buttonGray,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/icons/${geticon(tab)}.png',
                                  width: 25,
                                  height: 25,
                                ),
                              ),
                            ),
                            const VSpace(space: 6),
                            Text(
                              getTabText(tab),
                              style: AppTextStyle.body(
                                color: _currentTab == tab
                                    ? AppColors.textDarkGray
                                    : Colors.transparent,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHorizontalMargins(
                  child: _renderTab(),
                ),
                const PageEnd(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum Tabs {
  details,
  history,
  settings,
}
