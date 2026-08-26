import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/main.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

class NoLoginTopBar extends StatelessWidget implements PreferredSizeWidget {
  final Color color;
  final String? title;
  final bool isBlueIcon;

  const NoLoginTopBar({
    super.key,
    required this.color,
    this.title,
    this.isBlueIcon = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final double padding = MediaQuery.of(context).size.width * 0.1;

    return Container(
      color: color,
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: EdgeInsets.only(
              left: padding,
              right: padding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    navigatorKey.currentState?.pop();
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(isBlueIcon
                            ? 'assets/icons/back-blue.png'
                            : 'assets/icons/back.png'),
                      ),
                    ),
                  ),
                ),
                const HSpace(space: 16),
                Text(
                  title ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
