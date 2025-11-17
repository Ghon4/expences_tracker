import 'dart:io';

import 'package:expences_tracker/src/core/constants/category_icons.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../bloc/add_expense_bloc.dart';
import '../bloc/add_category_dialog_bloc.dart';

enum ReceiptSource { camera, gallery, file }

class AddExpensePage extends StatelessWidget {
  const AddExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddExpenseBloc(
        expenseRepository: context.read<ExpenseRepository>(),
        currencyRepository: context.read<CurrencyRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
      )..add(const AddExpenseInitialized()),
      child: const AddExpenseView(),
    );
  }
}

class AddExpenseView extends StatefulWidget {
  const AddExpenseView({super.key});

  @override
  State<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<AddExpenseView> {
  final _amountController = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddExpenseBloc, AddExpenseState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AddExpenseStatus.success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Expense saved')));
          Navigator.of(context).maybePop();
        } else if (state.status == AddExpenseStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to save expense'),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Add Expense'),
        ),
        body: SafeArea(
          child: BlocBuilder<AddExpenseBloc, AddExpenseState>(
            builder: (context, state) {
              // Sync controller with state amountText only if different
              // This handles initialization and external state changes
              // but won't interfere with user typing since onChanged updates state
              if (_amountController.text != state.amountText) {
                final cursorPosition = _amountController.selection.baseOffset;
                _amountController.text = state.amountText;
                // Try to preserve cursor position, or move to end if text changed significantly
                final newLength = state.amountText.length;
                final newPosition = cursorPosition <= newLength
                    ? cursorPosition
                    : newLength;
                _amountController.selection = TextSelection.collapsed(
                  offset: newPosition,
                );
              }

              return SingleChildScrollView(
                padding: AppStyles.paddingScreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Category',
                          style: AppTypography.titleMedium,
                        ),
                        const SizedBox(height: AppStyles.spacingSM),
                        _CategoryDropdown(
                          state: state,
                          onAddCategory: () => _showAddCategoryDialog(context),
                        ),
                        if (state.categoryError != null) ...[
                          const SizedBox(height: AppStyles.spacingXS),
                          Text(
                            state.categoryError!,
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppStyles.spacingLG),
                    _AmountSection(
                      amountController: _amountController,
                      state: state,
                      onAmountChanged: (value) {
                        context.read<AddExpenseBloc>().add(
                          AddExpenseAmountTextChanged(value),
                        );
                      },
                      onCurrencyChanged: (currencyCode) {
                        context.read<AddExpenseBloc>().add(
                          AddExpenseCurrencyChanged(currencyCode),
                        );
                      },
                    ),
                    const SizedBox(height: AppStyles.spacingLG),
                    _DateField(
                      date: state.date,
                      dateError: state.dateError,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: state.date,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null && context.mounted) {
                          context.read<AddExpenseBloc>().add(
                            AddExpenseDateChanged(picked),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: AppStyles.spacingLG),
                    _ReceiptField(
                      receiptPath: state.receiptPath,
                      onUploadPressed: () => _pickReceipt(context),
                      onRemovePressed: () => context.read<AddExpenseBloc>().add(
                        const AddExpenseReceiptChanged(null),
                      ),
                    ),

                    const SizedBox(height: AppStyles.spacingLG),
                    _CategoriesGrid(
                      state: state,
                      onCategorySelected: (category) {
                        context.read<AddExpenseBloc>().add(
                          AddExpenseCategoryChanged(category),
                        );
                      },
                      onAddCategory: () => _showAddCategoryDialog(context),
                    ),
                    // const SizedBox(height: AppStyles.spacingLG),
                    // _KindSelector(
                    //   selected: state.kind,
                    //   onChanged: (kind) => context.read<AddExpenseBloc>().add(
                    //     AddExpenseKindChanged(kind),
                    //   ),
                    // ),
                    const SizedBox(height: AppStyles.spacingLG),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            state.isValid &&
                                state.status != AddExpenseStatus.submitting
                            ? () => context.read<AddExpenseBloc>().add(
                                const AddExpenseSubmitted(),
                              )
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              state.isValid &&
                                  state.status != AddExpenseStatus.submitting
                              ? AppColors.primary
                              : AppColors.disabled,
                          foregroundColor:
                              state.isValid &&
                                  state.status != AddExpenseStatus.submitting
                              ? Colors.white
                              : AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppStyles.spacingLG,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppStyles.radiusMD + AppStyles.spacingXS,
                            ),
                          ),
                          disabledBackgroundColor: AppColors.disabled,
                          disabledForegroundColor: AppColors.textSecondary,
                        ),
                        child: state.status == AddExpenseStatus.submitting
                            ? const SizedBox(
                                width:
                                    AppStyles.iconSizeMD - AppStyles.spacingXS,
                                height:
                                    AppStyles.iconSizeMD - AppStyles.spacingXS,
                                child: CircularProgressIndicator(
                                  strokeWidth:
                                      AppStyles.loadingIndicatorStrokeWidth,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'Save',
                                style: AppTypography.buttonText,
                              ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pickReceipt(BuildContext context) async {
    final bloc = context.read<AddExpenseBloc>();
    final option = await showModalBottomSheet<ReceiptSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.of(ctx).pop(ReceiptSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(ctx).pop(ReceiptSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: const Text('Choose file'),
              onTap: () => Navigator.of(ctx).pop(ReceiptSource.file),
            ),
          ],
        ),
      ),
    );

    if (option == null) return;

    String? savedPath;

    if (option == ReceiptSource.file) {
      // Pick a file using file_picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.single;
        if (platformFile.path != null) {
          savedPath = await _persistFile(File(platformFile.path!));
        } else if (platformFile.bytes != null) {
          // Handle case where file is provided as bytes (e.g., web)
          savedPath = await _persistFileFromBytes(
            platformFile.bytes!,
            platformFile.name,
          );
        }
      }
    } else {
      // Pick an image using image_picker
      final file = await _picker.pickImage(
        source: option == ReceiptSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: AppStyles.imageQuality,
      );
      if (file != null) {
        savedPath = await _persistReceipt(file);
      }
    }

    if (savedPath != null && mounted) {
      bloc.add(AddExpenseReceiptChanged(savedPath));
    }
  }

  Future<String> _persistReceipt(XFile file) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(docsDir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
    final savedFile = await File(
      file.path,
    ).copy(p.join(receiptsDir.path, fileName));
    return savedFile.path;
  }

  Future<String> _persistFile(File file) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(docsDir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
    final savedFile = await file.copy(p.join(receiptsDir.path, fileName));
    return savedFile.path;
  }

  Future<String> _persistFileFromBytes(
    List<int> bytes,
    String originalName,
  ) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(docsDir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(originalName)}';
    final savedFile = File(p.join(receiptsDir.path, fileName));
    await savedFile.writeAsBytes(bytes);
    return savedFile.path;
  }

  Future<void> _showAddCategoryDialog(BuildContext context) async {
    final categoryRepository = context.read<CategoryRepository>();
    final bloc = context.read<AddExpenseBloc>();
    final nameController = TextEditingController();
    final defaultIcon = categoryIconMap.keys.first;

    final newCategory = await showDialog<Category>(
      context: context,
      builder: (ctx) {
        return BlocProvider(
          create: (_) => AddCategoryDialogBloc()
            ..add(AddCategoryDialogIconChanged(defaultIcon)),
          child: BlocBuilder<AddCategoryDialogBloc, AddCategoryDialogState>(
            builder: (ctx, dialogState) {
              final selectedIcon = dialogState.selectedIcon ?? defaultIcon;
              return AlertDialog(
                title: const Text('New Category'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: AppStyles.spacingMD),
                    Wrap(
                      spacing: AppStyles.spacingSM,
                      runSpacing: AppStyles.spacingSM,
                      children: categoryIconMap.entries
                          .map(
                            (entry) => ChoiceChip(
                              label: Icon(entry.value),
                              selected: selectedIcon == entry.key,
                              onSelected: (_) {
                                ctx.read<AddCategoryDialogBloc>().add(
                                      AddCategoryDialogIconChanged(entry.key),
                                    );
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      Navigator.of(ctx).pop(
                        Category(
                          id: const Uuid().v4(),
                          name: name,
                          iconName: selectedIcon,
                          isCustom: true,
                        ),
                      );
                    },
                    child: const Text('Add'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    nameController.dispose();

    if (newCategory != null && mounted) {
      await categoryRepository.upsert(newCategory);
      bloc.add(AddExpenseCategoryChanged(newCategory));
    }
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({required this.state, required this.onAddCategory});

  final AddExpenseState state;
  final VoidCallback onAddCategory;

  @override
  Widget build(BuildContext context) {
    if (state.categories.isEmpty) {
      return const Text('Add some categories first to continue.');
    }

    return GestureDetector(
      onTap: () => _showCategoryPicker(context),
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            hintText: state.category?.name ?? 'Select Category',
            prefixIcon: state.category != null
                ? Icon(
                    categoryIcon(state.category!.iconName),
                    color: AppColors.primary,
                  )
                : const Icon(Icons.category_outlined),
            suffixIcon: const Icon(Icons.keyboard_arrow_down),
            filled: true,
            fillColor: AppColors.inputFieldBackground,
            contentPadding: AppStyles.paddingInput,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderDefault,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderDefault,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderFocused,
            ),
          ),
          controller: TextEditingController(text: state.category?.name ?? ''),
        ),
      ),
    );
  }

  void _showCategoryPicker(BuildContext context) {
    final bloc = context.read<AddExpenseBloc>();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: AppStyles.paddingLG,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Category',
                      style: AppTypography.sectionTitle,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == state.categories.length) {
                      return ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Add Category'),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          onAddCategory();
                        },
                      );
                    }
                    final category = state.categories[index];
                    final isSelected = state.category?.id == category.id;
                    return ListTile(
                      leading: Icon(
                        categoryIcon(category.iconName),
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      title: Text(category.name),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () {
                        context.read<AddExpenseBloc>().add(
                          AddExpenseCategoryChanged(category),
                        );
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({
    required this.state,
    required this.onCategorySelected,
    required this.onAddCategory,
  });

  final AddExpenseState state;
  final ValueChanged<Category> onCategorySelected;
  final VoidCallback onAddCategory;

  static const List<Color> _categoryColors = AppColors.categoryColors;

  @override
  Widget build(BuildContext context) {
    if (state.categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Categories', style: AppTypography.titleMedium),
        const SizedBox(height: AppStyles.spacingMD),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: AppStyles.categoryGridColumns,
            crossAxisSpacing: AppStyles.spacingMD,
            mainAxisSpacing: AppStyles.spacingMD,
            childAspectRatio: AppStyles.categoryGridAspectRatio,
          ),
          itemCount: state.categories.length + 1,
          itemBuilder: (context, index) {
            if (index == state.categories.length) {
              return _CategoryGridItem(
                icon: Icons.add,
                label: 'Add Category',
                isSelected: false,
                categoryColor: AppColors.primary,
                onTap: onAddCategory,
                isAddIcon: true,
              );
            }
            final category = state.categories[index];
            final isSelected = state.category?.id == category.id;
            final categoryColor =
                _categoryColors[index % _categoryColors.length];
            return _CategoryGridItem(
              icon: categoryIcon(category.iconName),
              label: category.name,
              isSelected: isSelected,
              categoryColor: categoryColor,
              onTap: () => onCategorySelected(category),
            );
          },
        ),
      ],
    );
  }
}

class _CategoryGridItem extends StatelessWidget {
  const _CategoryGridItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.categoryColor,
    required this.onTap,
    this.isAddIcon,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final Color categoryColor;
  final VoidCallback onTap;
  final bool? isAddIcon;

  @override
  Widget build(BuildContext context) {
    // Use full opacity for selected, reduced opacity for unselected
    final backgroundColor = isSelected
        ? categoryColor
        : categoryColor.withOpacity(0.2);

    // Use full opacity for selected border, reduced opacity for unselected
    final borderColor = isSelected
        ? categoryColor
        : categoryColor.withOpacity(0.3);

    // Icon color: use white for selected (for better contrast), category color for unselected
    final iconColor = isSelected ? Colors.white : categoryColor;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: AppStyles.categoryGridIconSize,
            height: AppStyles.categoryGridIconSize,
            decoration: BoxDecoration(
              color: isAddIcon == true ? Colors.transparent : backgroundColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: AppStyles.borderFocused.width,
              ),
            ),
            child: Icon(icon, color: iconColor, size: AppStyles.iconSizeLG),
          ),
          const SizedBox(height: AppStyles.spacingSM),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountSection extends StatelessWidget {
  const _AmountSection({
    required this.amountController,
    required this.state,
    required this.onAmountChanged,
    required this.onCurrencyChanged,
  });

  final TextEditingController amountController;
  final AddExpenseState state;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onCurrencyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Amount', style: AppTypography.titleMedium),
        const SizedBox(height: AppStyles.spacingSM),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                key: const Key('amountField'),
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    // Allow empty input
                    if (newValue.text.isEmpty) {
                      return newValue;
                    }

                    // Remove any invalid characters (keep only digits and one decimal point)
                    var cleaned = newValue.text.replaceAll(
                      RegExp(r'[^\d.]'),
                      '',
                    );

                    // Ensure only one decimal point
                    final parts = cleaned.split('.');
                    if (parts.length > 2) {
                      cleaned = '${parts[0]}.${parts.sublist(1).join()}';
                    }

                    // Limit decimal places to 2
                    if (parts.length == 2 && parts[1].length > 2) {
                      cleaned = '${parts[0]}.${parts[1].substring(0, 2)}';
                    }

                    // Don't allow starting with decimal point
                    if (cleaned.startsWith('.')) {
                      cleaned = '0$cleaned';
                    }

                    // Preserve cursor position as much as possible
                    final oldLength = oldValue.text.length;
                    final newLength = cleaned.length;
                    final oldSelection = oldValue.selection.baseOffset;

                    int newOffset;
                    if (oldSelection == oldLength) {
                      // Cursor was at the end, keep it at the end
                      newOffset = newLength;
                    } else {
                      // Try to maintain relative position
                      final diff = newLength - oldLength;
                      newOffset = (oldSelection + diff).clamp(0, newLength);
                    }

                    return TextEditingValue(
                      text: cleaned,
                      selection: TextSelection.collapsed(offset: newOffset),
                    );
                  }),
                ],
                decoration: InputDecoration(
                  labelText: 'Amount',
                  hintText: 'e.g. 100',
                  filled: true,
                  fillColor: AppColors.inputFieldBackground,
                  contentPadding: AppStyles.paddingInput,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                    borderSide: state.amountError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : AppStyles.borderDefault,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                    borderSide: state.amountError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : AppStyles.borderDefault,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                    borderSide: state.amountError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : AppStyles.borderFocused,
                  ),
                  errorText: state.amountError,
                  errorStyle: AppTypography.bodySmall.copyWith(
                    color: Colors.red,
                  ),
                ),
                onChanged: onAmountChanged,
              ),
            ),
            const SizedBox(width: AppStyles.spacingMD),
            Expanded(child: _buildCurrencyField(context)),
          ],
        ),
        if (state.amountError != null) ...[
          const SizedBox(height: AppStyles.spacingXS),
          Text(
            state.amountError!,
            style: AppTypography.bodySmall.copyWith(color: Colors.red),
          ),
        ],
      ],
    );
  }

  Widget _buildCurrencyField(BuildContext context) {
    if (state.currencies.isEmpty) {
      return TextFormField(
        decoration: InputDecoration(
          hintText: 'Loading...',
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
          filled: true,
          fillColor: AppColors.inputFieldBackground,
          contentPadding: AppStyles.paddingInput,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusInput),
            borderSide: AppStyles.borderDefault,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusInput),
            borderSide: AppStyles.borderDefault,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppStyles.radiusInput),
            borderSide: AppStyles.borderFocused,
          ),
        ),
        enabled: false,
        controller: TextEditingController(text: state.currencyCode),
      );
    }

    return GestureDetector(
      onTap: () => _showCurrencyPicker(context),
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            hintText: state.currencyCode,
            suffixIcon: const Icon(Icons.keyboard_arrow_down),
            filled: true,
            fillColor: AppColors.inputFieldBackground,
            contentPadding: AppStyles.paddingInput,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderDefault,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderDefault,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              borderSide: AppStyles.borderFocused,
            ),
          ),
          controller: TextEditingController(text: state.currencyCode),
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context) {
    final bloc = context.read<AddExpenseBloc>();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: AppStyles.paddingLG,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Currency',
                      style: AppTypography.sectionTitle,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.currencies.length,
                  itemBuilder: (context, index) {
                    final currency = state.currencies[index];
                    final isSelected = state.currencyCode == currency;
                    return ListTile(
                      leading: const Icon(
                        Icons.currency_exchange_outlined,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(currency),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () {
                        onCurrencyChanged(currency);
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap, this.dateError});

  final DateTime date;
  final VoidCallback onTap;
  final String? dateError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: TextFormField(
              decoration: InputDecoration(
                labelText: 'Date',
                suffixIcon: const Icon(Icons.calendar_today_outlined),
                filled: true,
                fillColor: AppColors.inputFieldBackground,
                contentPadding: AppStyles.paddingInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                  borderSide: dateError != null
                      ? const BorderSide(color: Colors.red, width: 1.5)
                      : AppStyles.borderDefault,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                  borderSide: dateError != null
                      ? const BorderSide(color: Colors.red, width: 1.5)
                      : AppStyles.borderDefault,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                  borderSide: dateError != null
                      ? const BorderSide(color: Colors.red, width: 1.5)
                      : AppStyles.borderFocused,
                ),
                errorText: dateError,
                errorStyle: AppTypography.bodySmall.copyWith(color: Colors.red),
              ),
              controller: TextEditingController(text: formatDatePicker(date)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptField extends StatelessWidget {
  const _ReceiptField({
    required this.receiptPath,
    required this.onUploadPressed,
    required this.onRemovePressed,
  });

  final String? receiptPath;
  final VoidCallback onUploadPressed;
  final VoidCallback onRemovePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Attach Receipt', style: AppTypography.titleMedium),
        const SizedBox(height: AppStyles.spacingMD),
        if (receiptPath == null)
          GestureDetector(
            onTap: onUploadPressed,
            child: Container(
              width: double.infinity,
              padding: AppStyles.paddingInput,
              decoration: BoxDecoration(
                color: AppColors.inputFieldBackground,
                borderRadius: BorderRadius.circular(AppStyles.radiusInput),
                border: Border.all(color: AppColors.borderColor),
                boxShadow: AppStyles.softShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('(file/image)', style: AppTypography.bodyLarge),
                  const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.textSecondary,
                    size: AppStyles.iconSizeLG,
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: AppStyles.paddingInput,
            decoration: BoxDecoration(
              color: AppColors.inputFieldBackground,
              borderRadius: BorderRadius.circular(AppStyles.radiusInput),
              border: Border.all(color: AppColors.borderColor),
              boxShadow: AppStyles.softShadow,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppStyles.spacingMD),
                Expanded(
                  child: Text(
                    p.basename(receiptPath!),
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: AppStyles.iconSizeMD),
                  onPressed: onRemovePressed,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KindSelector extends StatelessWidget {
  const _KindSelector({required this.selected, required this.onChanged});

  final ExpenseKind selected;
  final ValueChanged<ExpenseKind> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Type', style: AppTypography.titleMedium),
        const SizedBox(height: AppStyles.spacingMD),
        Row(
          children: [
            Expanded(
              child: _TypeButton(
                label: 'Expense',
                icon: Icons.check,
                isSelected: selected == ExpenseKind.expense,
                onTap: () => onChanged(ExpenseKind.expense),
              ),
            ),
            const SizedBox(width: AppStyles.spacingMD),
            Expanded(
              child: _TypeButton(
                label: 'Income',
                icon: Icons.add,
                isSelected: selected == ExpenseKind.income,
                onTap: () => onChanged(ExpenseKind.income),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppStyles.paddingButton,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.selectionPurple : AppColors.card,
          borderRadius: BorderRadius.circular(
            AppStyles.radiusMD + AppStyles.spacingXS,
          ),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderColor,
            width: isSelected
                ? AppStyles.borderFocused.width
                : AppStyles.borderDefault.width,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              Icon(
                Icons.check,
                size: AppStyles.iconSizeMD - AppStyles.spacingXS,
                color: AppColors.primary,
              )
            else
              Icon(
                icon,
                size: AppStyles.iconSizeMD - AppStyles.spacingXS,
                color: AppColors.textSecondary,
              ),
            const SizedBox(width: AppStyles.spacingSM),
            Text(
              label,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
