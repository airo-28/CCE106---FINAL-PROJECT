import 'package:flutter/material.dart';
import '../../core/config.dart';
import '../../core/theme.dart';

class WashNowAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;

  const WashNowAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          if (AppConfig.showStudentTag && AppConfig.studentName.isNotEmpty)
            Text(
              AppConfig.studentName,
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.2,
              ),
            ),
        ],
      ),
      leading: leading,
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight +
            (AppConfig.showStudentTag && AppConfig.studentName.isNotEmpty ? 14.0 : 0.0) +
            (bottom?.preferredSize.height ?? 0.0),
      );
}
