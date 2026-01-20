import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(AppIcons.back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            AppConstants.logoPath,
            height: 40,
            width: 40,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.recycling,
                size: 40,
                color: AppConstants.primaryColor,
              );
            },
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: AppConstants.appBarTextStyle,
          ),
        ],
      ),
      centerTitle: true,
      actions: actions,
    );
  }
}