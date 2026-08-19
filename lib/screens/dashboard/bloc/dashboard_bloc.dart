import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

/// Drives the dashboard's bottom-navigation tab index.
///
/// Created per-route by the [BlocProvider] in `routes/app_router.dart`, so it
/// is disposed when the dashboard is popped.
///
/// TODO: replace the two placeholder tabs with your app's real screens.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardState()) {
    on<DashboardTabChanged>(_onTabChanged);
  }

  void _onTabChanged(DashboardTabChanged event, Emitter<DashboardState> emit) {
    if (event.index == state.currentIndex) return;
    emit(DashboardState(currentIndex: event.index));
  }
}
