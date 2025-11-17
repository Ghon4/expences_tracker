part of 'dashboard_ui_bloc.dart';

class DashboardUiState extends Equatable {
  const DashboardUiState({
    this.isBalanceExpanded = true,
  });

  final bool isBalanceExpanded;

  DashboardUiState copyWith({
    bool? isBalanceExpanded,
  }) {
    return DashboardUiState(
      isBalanceExpanded: isBalanceExpanded ?? this.isBalanceExpanded,
    );
  }

  @override
  List<Object> get props => [isBalanceExpanded];
}

