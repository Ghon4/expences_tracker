part of 'shell_bloc.dart';

abstract class ShellEvent extends Equatable {
  const ShellEvent();

  @override
  List<Object> get props => [];
}

class ShellNavigationIndexChanged extends ShellEvent {
  const ShellNavigationIndexChanged(this.index);

  final int index;

  @override
  List<Object> get props => [index];
}

