import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class TmAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const TmAppbar({super.key, this.title = 'All Tasks'});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.PColor,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
