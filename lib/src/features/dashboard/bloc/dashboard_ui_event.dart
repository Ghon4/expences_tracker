part of 'dashboard_ui_bloc.dart';

abstract class DashboardUiEvent extends Equatable {
  const DashboardUiEvent();

  @override
  List<Object> get props => [];
}

class DashboardUiBalanceCardToggled extends DashboardUiEvent {
  const DashboardUiBalanceCardToggled();
}

