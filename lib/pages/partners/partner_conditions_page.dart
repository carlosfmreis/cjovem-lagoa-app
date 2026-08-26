import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/pages/base_page.dart';
import 'package:jovem_lagoa_app/widgets/page_end.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class PartnerConditionsPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final Function onBack;

  const PartnerConditionsPage({
    super.key,
    required this.data,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return BasePage(
      backgroundColor: Colors.white,
      withScroll: true,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VSpace(space: 16),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  onBack();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/icons/back.png'),
                    ),
                  ),
                ),
              ),
              const HSpace(space: 16),
              Text(
                'Condições',
                style: AppTextStyle.pageTitle(
                  color: AppColors.textDarkGray,
                ),
              ),
            ],
          ),
          const VSpace(space: 16),
          Text(
            data['name'],
            style: AppTextStyle.body(
              fontWeight: FontWeight.w500,
              color: AppColors.textDarkGray,
            ),
          ),
          const VSpace(space: 16),
          Text(
            data['conditions'],
            style: AppTextStyle.body(
              color: AppColors.textGray,
            ),
          ),
          const PageEnd(),
        ],
      ),
    );
  }
}
