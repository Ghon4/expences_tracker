import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'dashboard_ui_event.dart';
part 'dashboard_ui_state.dart';

class DashboardUiBloc extends Bloc<DashboardUiEvent, DashboardUiState> {
  DashboardUiBloc() : super(const DashboardUiState()) {
    on<DashboardUiBalanceCardToggled>(_onBalanceCardToggled);
  }

  void _onBalanceCardToggled(
    DashboardUiBalanceCardToggled event,
    Emitter<DashboardUiState> emit,
  ) {
    emit(state.copyWith(isBalanceExpanded: !state.isBalanceExpanded));
  }
}

