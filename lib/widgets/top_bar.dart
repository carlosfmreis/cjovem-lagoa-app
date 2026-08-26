import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/widgets/notifications_bell.dart';
import 'package:provider/provider.dart';

class TopBar extends StatefulWidget implements PreferredSizeWidget {
  const TopBar({super.key});

  @override
  State<TopBar> createState() => _TopBarState();

  @override
  Size get preferredSize => const Size.fromHeight(56.0);
}

class _TopBarState extends State<TopBar> {
  @override
  Widget build(BuildContext context) {
    final ScaffoldState scaffoldState = Scaffold.of(context);
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarOpacity: 0,
      forceMaterialTransparency: true,
      title: Padding(
        padding: EdgeInsets.only(
          left: MediaQuery.of(context).size.width * 0.1 - 16,
        ),
        child: Consumer<TopBarThemeProvider>(
          builder: (context, provider, child) => Image.asset(
            provider.currentTheme == TopBarThemes.white
                ? 'assets/app-bar-logo-white.png'
                : 'assets/app-bar-logo-colors.png',
            width: 97,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(
            right: MediaQuery.of(context).size.width * 0.1,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              const NotificationsBell(),
              Consumer<TopBarThemeProvider>(
                builder: (context, provider, child) => IconButton(
                  icon: Image.asset(
                    'assets/icons/three-dots.png',
                    color: provider.currentTheme == TopBarThemes.white
                        ? Colors.white
                        : AppColors.iconsGray,
                    width: 6,
                  ),
                  onPressed: () {
                    scaffoldState.isEndDrawerOpen
                        ? scaffoldState.closeEndDrawer()
                        : scaffoldState.openEndDrawer();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
