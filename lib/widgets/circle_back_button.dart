import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CircleBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CircleBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.pop(context),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.chevron_left, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  const ScreenHeader({super.key, required this.title, this.trailing, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Row(
        children: [
          CircleBackButton(onPressed: onBack),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: AppTextStyles.headline)),
          ?trailing,
        ],
      ),
    );
  }
}
