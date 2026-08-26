import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/data/api_client.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/data/pages.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/core/utils/secure_storage.dart';
import 'package:jovem_lagoa_app/core/utils/string_utils.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/widgets/loader.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Menu extends StatefulWidget {
  final Function(String message) onError;

  const Menu({super.key, required this.onError});

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  final SecureStorage _secureStorage = SecureStorage();
  final ApiClient _apiClient = ApiClient();

  bool _isLogginOut = false;
  int _selectedMenu = 0;

  Future<void> _logout() async {
    if (!_isLogginOut) {
      setState(() {
        _selectedMenu = 4;
        _isLogginOut = true;
      });
      await _apiClient.post(endpoint: '/auth/logout');
      await _secureStorage.clear();
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil(RouteNames.login, (route) => false);
    }
  }

  Future<void> _openLink(String link) async {
    final Uri uri = Uri.parse(link);
    try {
      await launchUrl(uri);
    } on Exception {
      widget.onError('Não foi possível abrir o endereço.');
    }
  }

  void _navigate({
    required int menuIndex,
    required AppPage page,
  }) {
    final PagesProvider pagesProvider =
        Provider.of<PagesProvider>(context, listen: false);
    setState(() {
      _selectedMenu = menuIndex;
    });
    pagesProvider.set(page);
    Scaffold.of(context).closeEndDrawer();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.90,
      backgroundColor: AppColors.green,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const VSpace(space: 16),
            Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 30,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () {
                      Scaffold.of(context).closeEndDrawer();
                    },
                    icon: Consumer<CurrentCardProvider>(
                      builder: (context, provider, child) => const ImageIcon(
                        AssetImage('assets/icons/menu-arrow.png'),
                        color: Colors.white,
                        size: 29,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        width: 142,
                        height: 142,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha((255.0 * 0.21).round()),
                        ),
                        child: Center(
                          child: Consumer<CurrentCardProvider>(
                            builder: (context, provider, child) => Container(
                              width: 111,
                              height: 111,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: provider.data?['photo'] != null &&
                                          provider.data?['photo'].isNotEmpty
                                      ? NetworkImage(
                                          '$storageBaseUrl/${provider.data?['photo']}',
                                        )
                                      : const AssetImage(
                                          'assets/default-photo.jpg',
                                        ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const VSpace(space: 8),
                      Consumer<CurrentCardProvider>(
                        builder: (context, provider, child) => Text(
                          StringUtils.firstAndLastName(provider.data?['name']),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MenuItem(
                    onTap: () {
                      _navigate(
                        menuIndex: 1,
                        page: AppPage.presidentMessage,
                      );
                    },
                    label: 'Mensagem Presidente',
                    isSelected: _selectedMenu == 1,
                  ),
                  const MenuSeparator(),
                  MenuItem(
                    onTap: () {
                      _navigate(
                        menuIndex: 2,
                        page: AppPage.suggestionsPage,
                      );
                    },
                    label: 'Sugestões',
                    isSelected: _selectedMenu == 2,
                  ),
                  const MenuSeparator(),
                  MenuItem(
                    onTap: () {
                      _navigate(
                        menuIndex: 3,
                        page: AppPage.contactPage,
                      );
                    },
                    label: 'Contactos',
                    isSelected: _selectedMenu == 3,
                  ),
                  const MenuSeparator(),
                  MenuItem(
                    onTap: () {
                      _logout();
                    },
                    label: 'Terminar sessão',
                    showLoading: _isLogginOut,
                    isSelected: _selectedMenu == 4 || _isLogginOut,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      _navigate(
                        menuIndex: 0,
                        page: AppPage.regulationPage,
                      );
                    },
                    child: const Text(
                      'Regulamento',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        height: 1,
                      ),
                    ),
                  ),
                  const VSpace(space: 8),
                  GestureDetector(
                    onTap: () {
                      _navigate(
                        menuIndex: 0,
                        page: AppPage.privacyPolicyPage,
                      );
                    },
                    child: const Text(
                      'Política de Privacidade',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        height: 1,
                      ),
                    ),
                  ),
                  const VSpace(space: 8),
                  GestureDetector(
                    onTap: () {
                      _navigate(
                        menuIndex: 0,
                        page: AppPage.termsAndConditionsPage,
                      );
                    },
                    child: const Text(
                      'Termos e Condições',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        height: 1,
                      ),
                    ),
                  ),
                  const VSpace(space: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          _openLink(facebookUrl);
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset('assets/icons/fb.png'),
                        ),
                      ),
                      const HSpace(space: 16),
                      GestureDetector(
                        onTap: () {
                          _openLink(instagramUrl);
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset('assets/icons/it.png'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const VSpace(space: 16),
          ],
        ),
      ),
    );
  }
}

class MenuSeparator extends StatelessWidget {
  const MenuSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: 30,
      ),
      child: Container(
        height: 1,
        color: Colors.white,
      ),
    );
  }
}

class MenuItem extends StatelessWidget {
  final Function() onTap;
  final String label;
  final bool showLoading;
  final bool isSelected;

  const MenuItem({
    super.key,
    required this.onTap,
    required this.label,
    this.showLoading = false,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.black.withAlpha((255.0 * 0.1).round())
              : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showLoading)
              const Loader(
                size: 17,
                color: Colors.white,
              ),
            if (showLoading)
              const HSpace(
                space: 16,
              ),
            Text(
              label,
              textAlign: TextAlign.right,
              style: AppTextStyle.body(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const HSpace(
              space: 40,
            ),
          ],
        ),
      ),
    );
  }
}
