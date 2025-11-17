import 'package:expences_tracker/src/core/constants/category_icons.dart';
import 'package:expences_tracker/src/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:expences_tracker/src/features/dashboard/bloc/dashboard_ui_bloc.dart';
import 'package:expences_tracker/src/features/filters/view/filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../expenses/view/expenses_list_page.dart';
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc(
        expenseRepository: context.read<ExpenseRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      )..add(const DashboardSubscriptionRequested()),
      child: const DashboardView(),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DashboardUiBloc(),
        ),
      ],
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, dashboardState) {
        if (dashboardState.status == DashboardStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (dashboardState.status == DashboardStatus.failure) {
          return AppEmptyState(
            message: 'Something went wrong loading your expenses.',
            icon: Icons.error_outline,
            action: AppButton(
              onPressed: () => context.read<DashboardBloc>().add(
                const DashboardSubscriptionRequested(),
              ),
              child: const Text('Retry'),
            ),
          );
        }

        return BlocBuilder<DashboardUiBloc, DashboardUiState>(
          builder: (context, uiState) {
            final formatter = NumberFormat.simpleCurrency(name: 'USD');
            final statusBarHeight = MediaQuery.of(context).padding.top;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        /// adjust height based on balance card state
                        height: uiState.isBalanceExpanded
                            ? AppStyles.headerHeightExpanded
                            : AppStyles.headerHeightCollapsed,
                        decoration: const BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryGradientStart,
                              AppColors.primaryGradientMiddle,
                              AppColors.primaryGradientEnd,
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(AppStyles.radiusXXXL),
                            bottomRight: Radius.circular(AppStyles.radiusXXXL),
                          ),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          AppStyles.spacingLG,
                          statusBarHeight + AppStyles.spacingSM,
                          AppStyles.spacingLG,
                          uiState.isBalanceExpanded
                              ? AppStyles.decorativeCircleMedium
                              : AppStyles.decorativeCircleSmall,
                        ),
                        child: _GreetingHeader(
                          filterLabel: dashboardState.filter.label,
                          onFilterTap: () async {
                            final filter = await showFilterSheet(
                              context,
                              dashboardState.filter,
                            );
                            if (filter != null && context.mounted) {
                              context.read<DashboardBloc>().add(
                                DashboardFilterChanged(filter),
                              );
                            }
                          },
                        ),
                      ),
                      // Decorative shape at top right of blue header (below filter)
                      Positioned(
                        top: AppStyles.spacingLG - AppStyles.spacingSM,
                        left: -AppStyles.spacingXL,
                        child: Container(
                          width: AppStyles.decorativeCircleLarge,
                          height: AppStyles.decorativeCircleLarge,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      // Smaller decorative shape at top right of blue header
                      Positioned(
                        top: AppStyles.spacingXXL + AppStyles.spacingXS,
                        left: -AppStyles.spacingLG,
                        child: Container(
                          width: AppStyles.decorativeCircleMedium,
                          height: AppStyles.decorativeCircleMedium,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppStyles.spacingLG,
                        right: AppStyles.spacingLG,

                        ///
                        top: AppStyles.totalsCardTopOffset,
                        child: _TotalsCard(
                          balance: formatter.format(dashboardState.totalBalance),
                          income: formatter.format(dashboardState.totalIncome),
                          expenses: formatter.format(dashboardState.totalExpenses),
                          isExpanded: uiState.isBalanceExpanded,
                          onToggle: () {
                            context.read<DashboardUiBloc>().add(
                                  const DashboardUiBalanceCardToggled(),
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppStyles.spacingLG,

                      /// recent expenses section top padding
                      uiState.isBalanceExpanded
                          ? AppStyles.spacingXXXXL * 2
                          : AppStyles.spacingXXXL - AppStyles.spacingSM,
                      AppStyles.spacingLG,
                      AppStyles.spacingXXXL,
                    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSectionHeader(
                      title: 'Recent Expenses',
                      actionLabel: 'See all',
                      onActionTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ExpensesListPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(
                      height: AppStyles.spacingLG - AppStyles.spacingSM,
                    ),
                    if (dashboardState.recentExpenses.isEmpty)
                      const _EmptyExpenseList()
                    else
                      ...dashboardState.recentExpenses.map(
                        (expense) => _ExpenseTile(
                          expense: expense,
                          category: dashboardState.categories.firstWhere(
                            (category) => category.id == expense.categoryId,
                            orElse: () => Category(
                              id: expense.categoryId,
                              name: 'Unknown',
                              iconName: 'category',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
          },
        );
        },
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.filterLabel, required this.onFilterTap});

  final String filterLabel;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: AppStyles.borderFocused.width,
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  'https://www.thetimes.com/imageserver/image/%2Fmethode%2Ftimes%2Fprod%2Fweb%2Fbin%2F0a209460-4442-11ea-a083-1ec392b38124.jpg?crop=1042%2C1042%2C29%2C131',
                  width: AppStyles.avatarSize,
                  height: AppStyles.avatarSize,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: AppStyles.avatarSize,
                      height: AppStyles.avatarSize,
                      color: AppColors.primary,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: AppStyles.iconSizeLG,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: AppStyles.avatarSize,
                      height: AppStyles.avatarSize,
                      color: AppColors.primary,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: AppStyles.borderDefault.width,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: AppStyles.spacingMD),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'Good Morning',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: AppStyles.spacingXS / 2),
                Text(
                  'Ghoniem',
                  style: AppTypography.headlineLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: onFilterTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppStyles.spacingLG - AppStyles.spacingSM,
              vertical: AppStyles.spacingSM - AppStyles.spacingXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppStyles.radiusSM),
              boxShadow: AppStyles.subtleShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filterLabel, style: AppTypography.bodyMedium),
                const SizedBox(width: AppStyles.spacingXS),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: AppStyles.iconSizeSM,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.isExpanded,
    required this.onToggle,
  });

  final String balance;
  final String income;
  final String expenses;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryGradientStart,
                AppColors.primaryGradientMiddle,
                AppColors.primaryGradientEnd,
              ],
            ),
            borderRadius: BorderRadius.circular(AppStyles.radiusXXXL),
            boxShadow: AppStyles.floatingShadow,
          ),
          padding: AppStyles.paddingLG,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: onToggle,
                    child: Row(
                      children: [
                        Text(
                          'Total Balance',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.balanceCardText,
                          ),
                        ),
                        const SizedBox(width: AppStyles.spacingXS),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.balanceCardText,
                          size: AppStyles.iconSizeSM,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.more_horiz_outlined,
                      color: AppColors.balanceCardText,
                      size: AppStyles.iconSizeMD,
                    ),
                    onPressed: () {},
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              if (isExpanded) ...[
                Text(
                  balance,
                  style: AppTypography.currencyAmount.copyWith(
                    color: AppColors.balanceCardText,
                  ),
                ),
                const SizedBox(height: AppStyles.spacingLG),
                Row(
                  children: [
                    Expanded(
                      child: _CircularLabelValue(
                        label: '↓ Income',
                        value: income,
                        isIncome: true,
                      ),
                    ),
                    const SizedBox(
                      width: AppStyles.spacingLG - AppStyles.spacingSM,
                    ),
                    Expanded(
                      child: _CircularLabelValue(
                        label: '↑ Expenses',
                        value: expenses,
                        isIncome: false,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        // Decorative shape at bottom right
        Positioned(
          bottom: -AppStyles.spacingXXL - AppStyles.spacingXS,
          right: -AppStyles.spacingXXL - AppStyles.spacingXS,
          child: Container(
            width: AppStyles.decorativeCircleMedium,
            height: AppStyles.decorativeCircleMedium,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
        ),
        // Smaller decorative shape at bottom right
        Positioned(
          bottom: -AppStyles.spacingMD - AppStyles.spacingSM,
          right: -AppStyles.spacingMD - AppStyles.spacingSM,
          child: Container(
            width: AppStyles.decorativeCircleSmall,
            height: AppStyles.decorativeCircleSmall,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircularLabelValue extends StatelessWidget {
  const _CircularLabelValue({
    required this.label,
    required this.value,
    required this.isIncome,
  });

  final String label;
  final String value;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: AppStyles.iconSizeMD + AppStyles.spacingXS,
              height: AppStyles.iconSizeMD + AppStyles.spacingXS,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
              ),
              child: Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                size: AppStyles.iconSizeSM,
                color: AppColors.balanceCardText,
              ),
            ),
            const SizedBox(width: AppStyles.spacingSM),
            Text(
              isIncome ? 'Income' : 'Expenses',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.balanceCardText,
                fontSize: AppStyles.iconSizeSM,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppStyles.spacingSM),
        Text(
          "   $value",
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.balanceCardText,
            fontWeight: FontWeight.w700,
            fontSize: AppStyles.iconSizeSM2,
          ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.category});

  final Expense expense;
  final Category category;

  @override
  Widget build(BuildContext context) {
    final amount = NumberFormat.simpleCurrency(
      name: expense.currencyCode,
    ).format(expense.amount);
    final usdAmount = NumberFormat.simpleCurrency(
      name: 'USD',
    ).format(expense.usdAmount);
    final isExpense = expense.kind == ExpenseKind.expense;
    final showUsdConversion = expense.currencyCode.toUpperCase() != 'USD';
    // Format amount with negative sign for expenses
    final formattedAmount = isExpense ? '- $amount' : amount;
    final formattedUsdAmount = isExpense ? '- $usdAmount' : usdAmount;

    // Generate a pastel color based on category name hash
    final categoryHash = category.name.hashCode;
    final categoryColor = Color.alphaBlend(
      AppColors.categoryIconBackground,
      Color(categoryHash & 0xFFFFFF | 0xFF000000).withOpacity(0.3),
    );

    return Container(
      margin: const EdgeInsets.only(
        bottom: AppStyles.spacingLG - AppStyles.spacingSM,
      ),
      padding: AppStyles.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(
          AppStyles.radiusXXL + AppStyles.spacingXS,
        ),
        boxShadow: AppStyles.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: AppStyles.categoryIconSize,
            height: AppStyles.categoryIconSize,
            decoration: BoxDecoration(
              color: categoryColor,
              borderRadius: BorderRadius.circular(AppStyles.radiusLG),
            ),
            child: Icon(
              categoryIcon(category.iconName),
              color: AppColors.primary,
              size: AppStyles.iconSizeLG + AppStyles.spacingXS,
            ),
          ),
          const SizedBox(width: AppStyles.spacingMD + AppStyles.spacingXS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: AppTypography.cardTitle),
                const SizedBox(height: AppStyles.spacingXS),
                Text(
                  expense.notes ?? 'Manually',
                  style: AppTypography.cardSubtitle,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formattedAmount,
                style: isExpense
                    ? AppTypography.expenseAmount
                    : AppTypography.incomeAmount,
              ),
              if (showUsdConversion) ...[
                const SizedBox(height: AppStyles.spacingXS / 2),
                Text(
                  '≈ $formattedUsdAmount',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppStyles.spacingXS),
              Text(
                formatExpenseDate(expense.date),
                style: AppTypography.cardSubtitle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyExpenseList extends StatelessWidget {
  const _EmptyExpenseList();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: AppStyles.paddingXXL,
      child: Text(
        'No expenses yet. Tap + to add your first expense.',
        style: AppTypography.bodyLargeSecondary,
        textAlign: TextAlign.center,
      ),
    );
  }
}
