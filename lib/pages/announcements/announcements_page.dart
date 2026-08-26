import 'package:carousel_slider/carousel_slider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/announcements/announcement_page.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  final ApiClient _apiClient = ApiClient();

  BuildContext? _buildContext;

  bool _isLoading = true;
  Map<String, dynamic>? _data;
  int? _currentFilter;

  final Widget _loadingPage = const BasePage(
    backgroundColor: Colors.white,
    withScroll: false,
    child: Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Loader(
          size: 30,
          color: AppColors.darkBlue,
        ),
      ],
    ),
  );

  void _openPage(Map<String, dynamic> data) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => AnnouncementPage(
          data: data,
        ),
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final Response response =
          await _apiClient.get(endpoint: '$apiBaseUrl/news');
      setState(() {
        _data = response.data;
        _isLoading = false;
      });
    } on DioException {
      SnackbarUtils.showSnackbar(
        context: _buildContext!,
        message: 'Ocorreu um erro.',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TopBarThemeProvider>(context, listen: false)
          .set(TopBarThemes.colors);
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return _isLoading
        ? _loadingPage
        : BasePage(
            backgroundColor: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VSpace(space: 16),
                Text(
                  'Novidades em Destaque',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDarkGray,
                  ),
                ),
                const VSpace(space: 16),
                CarouselSlider(
                  items: [
                    ...(_data!['news'] as List)
                        .where((n) => n['featured'] == 1)
                        .map((n) => GestureDetector(
                              onTap: () {
                                _openPage(n);
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: Container(
                                  height: 193,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: NetworkImage(
                                        '$storageBaseUrl/${n['photo']}',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )),
                  ],
                  options: CarouselOptions(
                    height: 193,
                    aspectRatio: 16 / 9,
                    viewportFraction: 0.7,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                    reverse: false,
                    autoPlay: true,
                    autoPlayInterval: Duration(seconds: 5),
                    autoPlayAnimationDuration: Duration(milliseconds: 800),
                    autoPlayCurve: Curves.easeInOut,
                    enlargeCenterPage: false,
                    enlargeFactor: 0,
                    scrollDirection: Axis.horizontal,
                    disableCenter: false,
                  ),
                ),
                const VSpace(space: 16),
                Text(
                  'Filtrar por categoria',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDarkGray,
                  ),
                ),
                const VSpace(space: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...(_data!['categories'] as List)
                        .map((category) => _FilterButton(
                              category: category,
                              isSelected: category['id'] == _currentFilter,
                              onPressed: () {
                                setState(() {
                                  _currentFilter = category['id'];
                                });
                              },
                            )),
                    _FilterButton(
                      category: {
                        'category_name': 'Todos',
                      },
                      isSelected: _currentFilter == null,
                      onPressed: () {
                        setState(() {
                          _currentFilter = null;
                        });
                      },
                    ),
                  ],
                ),
                const VSpace(space: 16),
                ...(_data!['news'] as List)
                    .where((n) =>
                        n['category'] == _currentFilter ||
                        _currentFilter == null)
                    .map((n) => GestureDetector(
                          onTap: () {
                            _openPage(n);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 145,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          fit: BoxFit.cover,
                                          image: NetworkImage(
                                              '$storageBaseUrl/${n['photo']}'),
                                        ),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(10),
                                          bottomLeft: Radius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 145,
                                      decoration: BoxDecoration(
                                        color: AppColors.veryLightGray,
                                        borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(10),
                                          bottomRight: Radius.circular(10),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              n['title'],
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 21,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textDarkGray,
                                              ),
                                            ),
                                            const VSpace(space: 4),
                                            Text(
                                              n['description'],
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 19,
                                                color: AppColors.textDarkGray,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const VSpace(space: 24),
                            ],
                          ),
                        )),
                const PageEnd(),
              ],
            ),
          );
  }
}

class _FilterButton extends StatelessWidget {
  final Map<String, dynamic> category;
  final bool isSelected;
  final Function onPressed;

  const _FilterButton({
    required this.category,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onPressed();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: isSelected ? AppColors.darkBlue : AppColors.veryLightGray,
        ),
        child: Text(
          category['category_name'],
          style: TextStyle(
            fontSize: 19,
            color: isSelected ? Colors.white : AppColors.textGray,
          ),
        ),
      ),
    );
  }
}
