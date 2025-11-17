import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../add_expense/view/add_expense_page.dart';
import '../../dashboard/view/dashboard_page.dart';
import '../../profile/view/profile_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          DashboardPage(),
          _PlaceholderPage(title: 'Insights'),
          _PlaceholderPage(title: 'Receipts'),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: _CustomBottomNavigation(
        selectedIndex: _selectedIndex,
        onAddExpense: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AddExpensePage()));
        },
        onItemSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _CustomBottomNavigation extends StatelessWidget {
  const _CustomBottomNavigation({
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onAddExpense,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppStyles.navBarHeight,
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: AppStyles.cardShadow,
      ),
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                isSelected: selectedIndex == 0,
                onTap: () => onItemSelected(0),
              ),
              _NavItem(
                icon: Icons.insights_outlined,
                isSelected: selectedIndex == 1,
                onTap: () => onItemSelected(1),
              ),
              const SizedBox(
                width: AppStyles.fabSize,
              ), // Space for center button
              _NavItem(
                icon: Icons.receipt_long_outlined,
                isSelected: selectedIndex == 2,
                onTap: () => onItemSelected(2),
              ),
              _NavItem(
                icon: Icons.person_outline,
                isSelected: selectedIndex == 3,
                onTap: () => onItemSelected(3),
              ),
            ],
          ),
          Center(
            child: GestureDetector(
              onTap: onAddExpense,
              child: Container(
                width: AppStyles.fabSize,
                height: AppStyles.fabSize,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: AppStyles.fabShadow,
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: AppStyles.iconSizeXL,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: isSelected
              ? AppColors.primary
              : AppColors.textSecondary.withOpacity(0.5),
          size: AppStyles.iconSizeXXL,
        ),
      ),
    );
  }
}
