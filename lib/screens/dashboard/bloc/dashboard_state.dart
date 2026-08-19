part of 'dashboard_bloc.dart';

final class DashboardState extends Equatable {
  const DashboardState({this.currentIndex = 0});

  final int currentIndex;

  @override
  List<Object?> get props => [currentIndex];
}
