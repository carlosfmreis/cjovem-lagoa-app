import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/pages/home_page.dart';
import 'package:jovem_lagoa_app/pages/login_page.dart';
import 'package:jovem_lagoa_app/pages/register/no-card/nc_step1_page.dart';
import 'package:jovem_lagoa_app/pages/register/with-card/wc_form_page.dart';
import 'package:jovem_lagoa_app/pages/register/register_page.dart';
import 'package:jovem_lagoa_app/pages/reset_password_page.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case RouteNames.home:
      return MaterialPageRoute(
        builder: (_) => const HomePage(),
      );
    case RouteNames.login:
      return MaterialPageRoute(
        builder: (_) => const LoginPage(),
      );
    case RouteNames.register:
      return MaterialPageRoute(
        builder: (_) => const RegisterPage(),
      );
    case RouteNames.registerWithCard:
      return MaterialPageRoute(
        builder: (_) => const WcFormPage(),
      );
    case RouteNames.resetPassword:
      return MaterialPageRoute(
        builder: (_) => const ResetPasswordPage(),
      );
    case RouteNames.registerNoCard:
      return MaterialPageRoute(
        builder: (_) => NcStep1Page(),
      );
    default:
      return MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Page not found')),
        ),
      );
  }
}
