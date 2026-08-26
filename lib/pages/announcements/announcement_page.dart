import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/no_login_top_bar.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:url_launcher/url_launcher.dart';

class AnnouncementPage extends StatefulWidget {
  final Map<String, dynamic> data;
  final int? notificationId;

  const AnnouncementPage({
    super.key,
    required this.data,
    this.notificationId,
  });

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  final ApiClient _apiClient = ApiClient();

  Future<void> _openLink() async {
    final Uri uri = Uri.parse(widget.data['link']);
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
  void initState() {
    super.initState();
    if (widget.notificationId != null) {
      _apiClient.post(
        endpoint: '$apiBaseUrl/notifications/read',
        data: {
          'notification': widget.notificationId,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      backgroundColor: Colors.white,
      withPadding: false,
      withSafeAreaTop: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 380,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(50),
                  ),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: NetworkImage(
                      '$storageBaseUrl/${widget.data['photo']}',
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: NoLoginTopBar(
                  color: Colors.transparent,
                ),
              ),
            ],
          ),
          const VSpace(space: 16),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 8,
            ),
            child: Text(
              widget.data['title'],
              style: AppTextStyle.pageTitle(
                color: AppColors.textDarkGray,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 8,
            ),
            child: Text(
              widget.data['description'],
              style: AppTextStyle.body(
                color: AppColors.textDarkGray,
              ),
            ),
          ),
          const VSpace(space: 16),
          Center(
            child: ElevatedButton(
              onPressed: () {
                _openLink();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkBlue,
                maximumSize: const Size(170, 50),
                minimumSize: const Size(170, 50),
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'Link',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const VSpace(space: 16),
        ],
      ),
    );
  }
}
