import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppStyles.spacingLG),
      child: Row(
        children: [
          Container(
            width: AppStyles.avatarSize * 1.5,
            height: AppStyles.avatarSize * 1.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: AppStyles.iconSizeXXL,
            ),
          ),
          const SizedBox(width: AppStyles.spacingLG),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good ${_getGreeting()}',
                  style: AppTypography.bodyMediumSecondary,
                ),
                const SizedBox(height: AppStyles.spacingXS / 2),
                Text('Ghoniem', style: AppTypography.headlineLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Morning';
    } else if (hour < 17) {
      return 'Afternoon';
    } else {
      return 'Evening';
    }
  }
}
