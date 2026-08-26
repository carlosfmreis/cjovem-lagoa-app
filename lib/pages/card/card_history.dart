import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';

class CardHistory extends StatefulWidget {
  const CardHistory({super.key});

  @override
  State<CardHistory> createState() => _CardHistoryState();
}

class _CardHistoryState extends State<CardHistory> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  BuildContext? _buildContext;

  Map<String, List<Map<String, dynamic>>> _categorizeData(List data) {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final yesterday =
        DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: 1)));

    Map<String, List<Map<String, dynamic>>> categorizedData = {
      'hoje': [],
      'ontem': [],
      'antigos': [],
    };

    for (var item in data) {
      String dateStr = item['date'] ?? item['created_at'];
      DateTime date = DateTime.parse(dateStr);
      String formattedDate = DateFormat('yyyy-MM-dd').format(date);

      if (formattedDate == today) {
        categorizedData['hoje']!.add(item);
      } else if (formattedDate == yesterday) {
        categorizedData['ontem']!.add(item);
      } else {
        categorizedData['antigos']!.add(item);
      }
    }

    return categorizedData;
  }

  late Map<String, List<Map<String, dynamic>>> categorizedData;

  Future<void> _load() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final Response response =
          await _apiClient.get(endpoint: '$apiBaseUrl/points/history');
      setState(() {
        categorizedData = _categorizeData(response.data);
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
    _load();
  }

  @override
  Widget build(BuildContext context) {
    _buildContext = context;
    return _isLoading
        ? Center(
            child: Loader(
              color: AppColors.darkBlue,
              size: 20,
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              if (categorizedData['hoje']!.isNotEmpty)
                _Entry(
                  section: 'hoje',
                  data: categorizedData['hoje']!,
                ),
              if (categorizedData['ontem']!.isNotEmpty)
                _Entry(
                  section: 'ontem',
                  data: categorizedData['ontem']!,
                ),
              if (categorizedData['antigos']!.isNotEmpty)
                _Entry(
                  section: 'antigos',
                  data: categorizedData['antigos']!,
                ),
              if (categorizedData['hoje']!.isEmpty &&
                  categorizedData['ontem']!.isEmpty &&
                  categorizedData['antigos']!.isEmpty)
                Expanded(
                  child: Container(),
                ),
            ],
          );
  }
}

class _Entry extends StatelessWidget {
  final String section;
  final List<Map<String, dynamic>> data;

  String getDate(Map<String, dynamic> data) {
    final String date = data['date'] ?? data['created_at'];
    return DateFormat('dd/MM/yyyy').format(DateTime.parse(date));
  }

  const _Entry({
    required this.section,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(
          section,
          style: AppTextStyle.body(
            color: AppColors.textDarkGray,
            fontWeight: FontWeight.w500,
          ),
        ),
        ...data.map(
          (item) => Container(
            width: double.maxFinite,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.veryLightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  '${item['description']}\n${getDate(item)}',
                  style: AppTextStyle.body(
                    color: AppColors.textGray,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '${item['to_add'] == 1 ? '+' : '-'}${item['points']}',
                          textAlign: TextAlign.center,
                          textWidthBasis: TextWidthBasis.parent,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkBlue,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          'Pontos',
                          textAlign: TextAlign.center,
                          textWidthBasis: TextWidthBasis.parent,
                          style: AppTextStyle.body(
                            fontWeight: FontWeight.w500,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
