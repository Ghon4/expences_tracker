import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'shell_event.dart';
part 'shell_state.dart';

class ShellBloc extends Bloc<ShellEvent, ShellState> {
  ShellBloc() : super(const ShellState()) {
    on<ShellNavigationIndexChanged>(_onNavigationIndexChanged);
  }

  void _onNavigationIndexChanged(
    ShellNavigationIndexChanged event,
    Emitter<ShellState> emit,
  ) {
    emit(state.copyWith(selectedIndex: event.index));
  }
}

