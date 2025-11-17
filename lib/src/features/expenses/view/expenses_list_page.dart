import 'package:expences_tracker/src/features/filters/view/filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../filters/filter_presets.dart';
import '../bloc/expense_list_bloc.dart';

class ExpensesListPage extends StatelessWidget {
  const ExpensesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ExpenseListBloc(expenseRepository: context.read<ExpenseRepository>())
            ..add(ExpenseListFilterChanged(FilterPresets.thisMonth())),
      child: const ExpensesListView(),
    );
  }
}

class ExpensesListView extends StatefulWidget {
  const ExpensesListView({super.key});

  @override
  State<ExpensesListView> createState() => _ExpensesListViewState();
}

class _ExpensesListViewState extends State<ExpensesListView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter <
        AppStyles.scrollLoadMoreThreshold) {
      context.read<ExpenseListBloc>().add(const ExpenseListLoadMoreRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          BlocBuilder<ExpenseListBloc, ExpenseListState>(
            builder: (context, state) {
              return TextButton.icon(
                onPressed: () async {
                  final filter = await showFilterSheet(context, state.filter);
                  if (filter != null && context.mounted) {
                    context.read<ExpenseListBloc>().add(
                      ExpenseListFilterChanged(filter),
                    );
                  }
                },
                icon: const Icon(Icons.filter_alt_outlined),
                label: Text(state.filter.label),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ExpenseListBloc, ExpenseListState>(
        builder: (context, state) {
          if (state.status == ExpenseListStatus.initial ||
              state.status == ExpenseListStatus.loading) {
            return const Center(child: AppLoadingIndicator());
          }

          if (state.status == ExpenseListStatus.failure) {
            return AppEmptyState(
              message: state.errorMessage ?? 'Unable to load expenses',
              icon: Icons.error_outline,
              action: AppButton(
                onPressed: () => context.read<ExpenseListBloc>().add(
                  ExpenseListFilterChanged(state.filter),
                ),
                child: const Text('Retry'),
              ),
            );
          }

          if (state.expenses.isEmpty) {
            return AppEmptyState(
              message: 'No expenses for this filter.',
              icon: Icons.receipt_long_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ExpenseListBloc>().add(const ExpenseListRefreshed());
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: AppStyles.paddingScreen,
              itemCount: state.expenses.length + (state.hasReachedEnd ? 0 : 1),
              itemBuilder: (context, index) {
                if (index >= state.expenses.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: AppStyles.spacingLG,
                    ),
                    child: Center(
                      child: AppLoadingIndicator(size: AppLoadingSize.small),
                    ),
                  );
                }
                final expense = state.expenses[index];
                return _ExpenseTile(expense: expense);
              },
            ),
          );
        },
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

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

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppStyles.spacingMD),
      padding: AppStyles.paddingLG,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.notes ?? expense.categoryId,
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: AppStyles.spacingXS),
                Text(
                  DateFormat('MMM d, h:mm a').format(expense.date),
                  style: AppTypography.cardSubtitle,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isExpense ? '-$amount' : amount,
                style: isExpense
                    ? AppTypography.expenseAmount
                    : AppTypography.incomeAmount,
              ),
              if (showUsdConversion) ...[
                const SizedBox(height: AppStyles.spacingXS / 2),
                Text(
                  '≈ ${isExpense ? '-' : ''}$usdAmount',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
