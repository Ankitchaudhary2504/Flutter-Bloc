part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => const [];
}

final class DashboardTabChanged extends DashboardEvent {
  const DashboardTabChanged(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}
