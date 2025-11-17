import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../data/services/export_service.dart';
import '../bloc/profile_bloc.dart';

class ExportSection extends StatelessWidget {
  const ExportSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: 'Export Data'),
        BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            final isExporting = state.status == ProfileStatus.exporting;
            final exportSuccess = state.status == ProfileStatus.exportSuccess;
            final exportFailure = state.status == ProfileStatus.exportFailure;

            return AppCard(
              child: Column(
                children: [
                  AppButton(
                    onPressed: isExporting
                        ? null
                        : () {
                            context.read<ProfileBloc>().add(
                              const ProfileExportRequested(ExportFormat.csv),
                            );
                          },
                    variant: AppButtonVariant.primary,
                    icon: Icons.file_download,
                    isLoading: isExporting,
                    child: const Text('Export to CSV'),
                  ),
                  const SizedBox(height: AppStyles.spacingMD),
                  AppButton(
                    onPressed: isExporting
                        ? null
                        : () {
                            context.read<ProfileBloc>().add(
                              const ProfileExportRequested(ExportFormat.pdf),
                            );
                          },
                    variant: AppButtonVariant.secondary,
                    icon: Icons.picture_as_pdf,
                    isLoading: isExporting,
                    child: const Text('Export to PDF'),
                  ),
                  if (exportSuccess && state.exportFilePath != null) ...[
                    const SizedBox(height: AppStyles.spacingMD),
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingMD),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppStyles.radiusSM),
                        border: Border.all(
                          color: AppColors.success.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: AppStyles.iconSizeMD,
                              ),
                              const SizedBox(width: AppStyles.spacingSM),
                              Expanded(
                                child: Text(
                                  'Export successful!',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppStyles.spacingSM),
                          AppButton(
                            onPressed: () async {
                              if (state.exportFilePath != null) {
                                try {
                                  await Share.shareXFiles([
                                    XFile(state.exportFilePath!),
                                  ], text: 'Expense export');
                                } catch (e) {
                                  if (context.mounted) {
                                    try {
                                      await Share.share(
                                        'Expense export file: ${state.exportFilePath}',
                                        subject: 'Expense Export',
                                      );
                                    } catch (e2) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Unable to share file. File saved at: ${state.exportFilePath}',
                                            ),
                                            duration: const Duration(
                                              seconds: 5,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                }
                              }
                            },
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.small,
                            icon: Icons.share,
                            child: const Text('Share File'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (exportFailure && state.errorMessage != null) ...[
                    const SizedBox(height: AppStyles.spacingMD),
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingMD),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppStyles.radiusSM),
                        border: Border.all(
                          color: AppColors.danger.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppColors.danger,
                            size: AppStyles.iconSizeMD,
                          ),
                          const SizedBox(width: AppStyles.spacingSM),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
