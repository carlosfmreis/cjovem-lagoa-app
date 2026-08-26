import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/models/main_tabs.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/widgets/navigation_bar_button.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final double padding = MediaQuery.of(context).size.width * 0.1;

    return Positioned(
      bottom: 0,
      child: Padding(
        padding: EdgeInsets.only(
          left: padding,
          right: padding,
          bottom: 16,
        ),
        child: Container(
          width: MediaQuery.of(context).size.width - 60,
          height: 72,
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.red,
            borderRadius: BorderRadius.all(
              Radius.circular(36),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.18,
                decoration: const BoxDecoration(
                  color: AppColors.blackShadow,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.elliptical(42, 68),
                    right: Radius.elliptical(42, 68),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: MainTabs.values
                    .where((tab) => tab != MainTabs.none)
                    .map((tab) {
                  return NavigationBarButton(
                    tab: tab,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
