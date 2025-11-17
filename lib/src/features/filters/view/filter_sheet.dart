import 'package:flutter/material.dart';

import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../data/models/filter_range.dart' as models;
import '../filter_presets.dart';

Future<models.FilterRange?> showFilterSheet(
  BuildContext context,
  models.FilterRange current,
) {
  return showModalBottomSheet<models.FilterRange>(
    context: context,
    builder: (ctx) {
      final presets = FilterPresets.defaults();
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: AppStyles.spacingMD),
            Text('Filters', style: AppTypography.sectionTitle),
            Divider(height: AppStyles.spacingXXL),
            ...presets.map(
              (filter) => RadioListTile<String>(
                value: filter.id,
                groupValue: current.id,
                onChanged: (_) => Navigator.of(ctx).pop(filter),
                title: Text(filter.label),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: const Text('Custom range'),
              onTap: () async {
                final range = await showDateRangePicker(
                  context: ctx,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  initialDateRange: DateTimeRange(
                    start: current.start,
                    end: current.end,
                  ),
                );
                if (range != null && ctx.mounted) {
                  Navigator.of(ctx).pop(
                    models.FilterRange(
                      id: 'custom_${range.start.millisecondsSinceEpoch}',
                      label:
                          '${range.start.month}/${range.start.day} - ${range.end.month}/${range.end.day}',
                      start: DateTime(
                        range.start.year,
                        range.start.month,
                        range.start.day,
                      ),
                      end: DateTime(
                        range.end.year,
                        range.end.month,
                        range.end.day,
                        23,
                        59,
                        59,
                      ),
                      isCustom: true,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

