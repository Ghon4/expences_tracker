import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'add_category_dialog_event.dart';
part 'add_category_dialog_state.dart';

class AddCategoryDialogBloc extends Bloc<AddCategoryDialogEvent, AddCategoryDialogState> {
  AddCategoryDialogBloc() : super(const AddCategoryDialogState()) {
    on<AddCategoryDialogIconChanged>(_onIconChanged);
    on<AddCategoryDialogReset>(_onReset);
  }

  void _onIconChanged(
    AddCategoryDialogIconChanged event,
    Emitter<AddCategoryDialogState> emit,
  ) {
    emit(state.copyWith(selectedIcon: event.iconKey));
  }

  void _onReset(
    AddCategoryDialogReset event,
    Emitter<AddCategoryDialogState> emit,
  ) {
    emit(const AddCategoryDialogState());
  }
}

