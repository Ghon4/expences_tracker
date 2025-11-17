part of 'add_category_dialog_bloc.dart';

abstract class AddCategoryDialogEvent extends Equatable {
  const AddCategoryDialogEvent();

  @override
  List<Object> get props => [];
}

class AddCategoryDialogIconChanged extends AddCategoryDialogEvent {
  const AddCategoryDialogIconChanged(this.iconKey);

  final String iconKey;

  @override
  List<Object> get props => [iconKey];
}

class AddCategoryDialogReset extends AddCategoryDialogEvent {
  const AddCategoryDialogReset();
}

