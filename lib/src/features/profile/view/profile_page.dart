import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../data/repositories/repositories.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/export_section.dart';
import '../widgets/profile_header.dart';
import '../widgets/stats_section.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(
        expenseRepository: context.read<ExpenseRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      )..add(const ProfileInitialized()),
      child: const ProfileView(),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state.status == ProfileStatus.initial ||
              state.status == ProfileStatus.loading) {
            return const Center(child: AppLoadingIndicator());
          }

          return SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileHeader(),
                StatsSection(
                  totalIncome: state.totalIncome,
                  totalExpenses: state.totalExpenses,
                  totalBalance: state.totalBalance,
                  expenseCount: state.expenseCount,
                  categoryCount: state.categoryCount,
                ),
                const SizedBox(height: AppStyles.spacingXL),
                const ExportSection(),
                const SizedBox(height: AppStyles.spacingXL),
              ],
            ),
          );
        },
      ),
    );
  }
}
