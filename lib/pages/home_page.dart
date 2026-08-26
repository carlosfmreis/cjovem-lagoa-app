import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/data/text_pages.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/utils/snackbar.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/pages/achievements/achievements_page.dart';
import 'package:jovem_lagoa_app/pages/announcements/announcements_page.dart';
import 'package:jovem_lagoa_app/pages/card/card_page.dart';
import 'package:jovem_lagoa_app/pages/contact_page.dart';
import 'package:jovem_lagoa_app/pages/delete_account_page.dart';
import 'package:jovem_lagoa_app/pages/notifications_page.dart';
import 'package:jovem_lagoa_app/pages/partners/partners_page.dart';
import 'package:jovem_lagoa_app/pages/suggestions_page.dart';
import 'package:jovem_lagoa_app/pages/text_page.dart';
import 'package:jovem_lagoa_app/widgets/menu.dart';
import 'package:jovem_lagoa_app/widgets/navigation_bar.dart';
import 'package:jovem_lagoa_app/widgets/top_bar.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

double topPadding = 0;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    OneSignal.initialize(oneSignalAppId);
    OneSignal.Notifications.requestPermission(true);
    OneSignal.Notifications.clearAll();
  }

  @override
  Widget build(BuildContext context) {
    topPadding = MediaQuery.of(context).viewPadding.top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const TopBar(),
      body: Stack(
        children: [
          Consumer<PagesProvider>(
            builder:
                (BuildContext context, PagesProvider value, Widget? child) {
              switch (value.currentPage) {
                case AppPage.suggestionsPage:
                  return const SuggestionsPage();
                case AppPage.privacyPolicyPage:
                  return const TextPage(page: TextPages.privacyPolicy);
                case AppPage.regulationPage:
                  return const TextPage(page: TextPages.regulation);
                case AppPage.termsAndConditionsPage:
                  return const TextPage(page: TextPages.termsAndConditions);
                case AppPage.partnersPage:
                  return const PartnersWrapperPage();
                case AppPage.cardPage:
                  return const CardPage();
                case AppPage.contactPage:
                  return const ContactPage();
                case AppPage.presidentMessage:
                  return const TextPage(page: TextPages.presidentMessage);
                case AppPage.announcementsPage:
                  return const AnnouncementsPage();
                case AppPage.achievementsPage:
                  return const AchievementsPage();
                case AppPage.notificationsPage:
                  return const NotificationsPage();
                case AppPage.deleteAccountPage:
                  return const DeleteAccountPage();
              }
            },
          ),
          const AppNavigationBar(),
        ],
      ),
      endDrawerEnableOpenDragGesture: true,
      endDrawer: Menu(onError: (String message) {
        navigatorKey.currentState?.pop();
        SnackbarUtils.showSnackbar(
          context: context,
          message: message,
        );
      }),
    );
  }
}
