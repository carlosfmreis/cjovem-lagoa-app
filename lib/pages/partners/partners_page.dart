import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/pages/partners/partner_conditions_page.dart';
import 'package:jovem_lagoa_app/pages/partners/partner_page.dart';
import 'package:jovem_lagoa_app/widgets/clickable.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class PartnersWrapperPage extends StatefulWidget {
  const PartnersWrapperPage({super.key});

  @override
  State<PartnersWrapperPage> createState() => _PartnersWrapperPageState();
}

class _PartnersWrapperPageState extends State<PartnersWrapperPage> {
  final List<Widget> _pages = [];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PartnersPage(
          onPartnerTap: (data) {
            setState(() {
              _pages.add(
                PartnerPage(
                  data: data,
                  onBack: () {
                    setState(() {
                      _pages.removeLast();
                    });
                  },
                  onConditions: () {
                    setState(() {
                      _pages.add(
                        PartnerConditionsPage(
                          data: data,
                          onBack: () {
                            setState(() {
                              _pages.removeLast();
                            });
                          },
                        ),
                      );
                    });
                  },
                ),
              );
            });
          },
        ),
        _pages.length == 1 ? _pages.elementAt(0) : const SizedBox.shrink(),
        _pages.length == 2 ? _pages.elementAt(1) : const SizedBox.shrink(),
      ],
    );
  }
}

class PartnersPage extends StatefulWidget {
  final Function(Map<String, dynamic> data) onPartnerTap;

  const PartnersPage({
    super.key,
    required this.onPartnerTap,
  });

  @override
  State<PartnersPage> createState() => _PartnersPageState();
}

class _PartnersPageState extends State<PartnersPage> {
  final ApiClient _client = ApiClient();

  String _partnerType = 'all';
  bool _isLoading = false;
  final List _data = [];
  final List _categories = [];

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
    });
    _data.clear();
    try {
      final Response response = await _client.get(
        endpoint: '/partners',
        parameters: {
          'category': _partnerType,
        },
      );
      _data.addAll(response.data['partners']);
      _categories.clear();
      _categories.addAll(response.data['categories']);
      _categories
          .sort((a, b) => a['category_name'].compareTo(b['category_name']));
      setState(() {
        _isLoading = false;
      });
    } on DioException {
      SnackbarUtils.showSnackbar(
        // ignore: use_build_context_synchronously
        context: context,
        message: 'Ocorreu um erro ao pedir os dados.',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.colors);
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      backgroundColor: Colors.white,
      withScroll: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VSpace(space: 16),
          Text(
            'Parceiros',
            style: AppTextStyle.pageTitle(
              color: AppColors.textDarkGray,
            ),
          ),
          const VSpace(space: 16),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: 1,
                  color: AppColors.borderGray,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Tab(
                    id: 'all',
                    text: 'Todos',
                    isActive: _partnerType == 'all',
                    onTap: () {
                      setState(() {
                        _partnerType = 'all';
                      });
                      _load();
                    },
                  ),
                  ..._categories.map((cat) {
                    final index = _categories.indexOf(cat);
                    final isLast = index == _categories.length - 1;
                    return Tab(
                      id: cat['id'].toString(),
                      text: cat['category_name'],
                      isActive: cat['id'].toString() == _partnerType,
                      isLast: isLast,
                      onTap: () {
                        setState(() {
                          _partnerType = cat['id'].toString();
                        });
                        _load();
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          _isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 55),
                    child: Loader(
                      size: 30,
                      color: AppColors.darkBlue,
                    ),
                  ),
                )
              : Expanded(
                  child: ListView.builder(
                    itemCount: _data.length,
                    itemBuilder: (context, index) => Partner(
                      data: _data[index],
                      isFirst: index == 0,
                      isLast: index == (_data.length - 1),
                      onTap: () {
                        widget.onPartnerTap(_data[index]);
                      },
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class Tab extends StatelessWidget {
  final String id;
  final String text;
  final bool isLast;
  final bool isActive;
  final Function onTap;

  const Tab({
    super.key,
    required this.id,
    required this.text,
    required this.isActive,
    this.isLast = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              right: isLast ? 0 : 30,
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    width: 4,
                    color: isActive ? AppColors.darkBlue : Colors.white,
                  ),
                ),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isActive ? AppColors.darkBlue : AppColors.textGray,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Partner extends StatelessWidget {
  final bool isFirst;
  final bool isLast;
  final Map<String, dynamic> data;
  final Function onTap;

  const Partner({
    super.key,
    required this.data,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: isFirst ? 20 : 10,
        bottom: isLast ? 0 : 10,
      ),
      child: Clickable(
        onTap: () {
          onTap();
        },
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage('$storageBaseUrl/${data['photo']}'),
                ),
              ),
            ),
            const HSpace(space: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['name'],
                    style: AppTextStyle.body(
                      color: AppColors.textDarkGray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    data['discount'].length > 59
                        ? '${data['discount'].substring(0, 59)}...'
                        : data['discount'],
                    style: const TextStyle(
                      fontSize: 21,
                      color: AppColors.textGray,
                    ),
                  ),
                ],
              ),
            ),
            const HSpace(space: 16),
            SizedBox(
              width: 34,
              height: 34,
              child: Image.asset(
                'assets/icons/plus_circle.png',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
