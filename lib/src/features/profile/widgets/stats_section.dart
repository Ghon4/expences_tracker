import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({
    super.key,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalBalance,
    required this.expenseCount,
    required this.categoryCount,
  });

  final double totalIncome;
  final double totalExpenses;
  final double totalBalance;
  final int expenseCount;
  final int categoryCount;

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: 'Statistics'),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: AppStyles.spacingMD,
          mainAxisSpacing: AppStyles.spacingMD,
          childAspectRatio: 1.5,
          children: [
            _StatCard(
              title: 'Total Income',
              value: numberFormat.format(totalIncome),
              icon: Icons.trending_up,
              color: AppColors.success,
            ),
            _StatCard(
              title: 'Total Expenses',
              value: numberFormat.format(totalExpenses),
              icon: Icons.trending_down,
              color: AppColors.danger,
            ),
            _StatCard(
              title: 'Net Balance',
              value: numberFormat.format(totalBalance),
              icon: Icons.account_balance_wallet,
              color: AppColors.primary,
            ),
            _StatCard(
              title: 'Transactions',
              value: expenseCount.toString(),
              icon: Icons.receipt_long,
              color: AppColors.secondary,
            ),
          ],
        ),
        const SizedBox(height: AppStyles.spacingMD),
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.category,
                color: AppColors.primary,
                size: AppStyles.iconSizeLG,
              ),
              const SizedBox(width: AppStyles.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Categories',
                      style: AppTypography.bodyMediumSecondary,
                    ),
                    const SizedBox(height: AppStyles.spacingXS / 2),
                    Text('$categoryCount', style: AppTypography.headlineMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: AppStyles.iconSizeLG),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.bodySmallSecondary),
              const SizedBox(height: AppStyles.spacingXS / 2),
              Text(
                value,
                style: AppTypography.titleMedium.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
