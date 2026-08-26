import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:jovem_lagoa_app/core/models/my_http_overrides.dart';
import 'package:jovem_lagoa_app/core/providers/current_card_provider.dart';
import 'package:jovem_lagoa_app/core/providers/current_tab_provider.dart';
import 'package:jovem_lagoa_app/core/providers/pages_provider.dart';
import 'package:jovem_lagoa_app/core/providers/top_bar_theme_provider.dart';
import 'package:jovem_lagoa_app/core/themes/theme.dart';
import 'package:jovem_lagoa_app/core/routes/app_routes.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    HttpOverrides.global = MyHttpOverrides();
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CurrentTabProvider()),
          ChangeNotifierProvider(create: (_) => TopBarThemeProvider()),
          ChangeNotifierProvider(create: (_) => PagesProvider()),
          ChangeNotifierProvider(create: (_) => CurrentCardProvider()),
        ],
        child: const MyApp(),
      ),
    );
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      onGenerateRoute: generateRoute,
      initialRoute: RouteNames.login,
      navigatorKey: navigatorKey,
    );
  }
}
