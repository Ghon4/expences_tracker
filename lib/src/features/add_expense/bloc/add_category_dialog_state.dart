part of 'add_category_dialog_bloc.dart';

class AddCategoryDialogState extends Equatable {
  const AddCategoryDialogState({
    this.selectedIcon,
  });

  final String? selectedIcon;

  AddCategoryDialogState copyWith({
    String? selectedIcon,
  }) {
    return AddCategoryDialogState(
      selectedIcon: selectedIcon ?? this.selectedIcon,
    );
  }

  @override
  List<Object?> get props => [selectedIcon];
}

