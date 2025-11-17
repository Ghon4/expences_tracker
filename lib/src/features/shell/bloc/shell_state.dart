part of 'shell_bloc.dart';

class ShellState extends Equatable {
  const ShellState({
    this.selectedIndex = 0,
  });

  final int selectedIndex;

  ShellState copyWith({
    int? selectedIndex,
  }) {
    return ShellState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  List<Object> get props => [selectedIndex];
}

