import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../api/connectivity_service.dart';

part 'connectivity_event.dart';
part 'connectivity_state.dart';

/// App-lifetime bloc holding online/offline state.
///
/// It does not navigate. The router's redirect reads this state and sends the
/// user to (and back from) the no-internet screen — see `routes/app_router.dart`.
/// That keeps "where am I" in exactly one place instead of having a service
/// push routes behind the router's back.
///
/// Starts optimistically ONLINE so the app never flashes the no-internet
/// screen during the async first check.
class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  ConnectivityBloc({required ConnectivityService connectivityService})
      : _service = connectivityService,
        super(const ConnectivityState.online()) {
    on<ConnectivityStarted>(_onStarted);
    on<ConnectivityChanged>(_onChanged);
    on<ConnectivityRetryRequested>(_onRetryRequested);
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _subscription;

  Future<void> _onStarted(
    ConnectivityStarted event,
    Emitter<ConnectivityState> emit,
  ) async {
    _subscription ??= _service.onStatusChange.listen(
      (isOnline) => add(ConnectivityChanged(isOnline: isOnline)),
    );
    add(ConnectivityChanged(isOnline: await _service.checkConnection()));
  }

  void _onChanged(ConnectivityChanged event, Emitter<ConnectivityState> emit) {
    emit(event.isOnline
        ? const ConnectivityState.online()
        : const ConnectivityState.offline());
  }

  /// Backs the "Retry" button on the no-internet screen.
  Future<void> _onRetryRequested(
    ConnectivityRetryRequested event,
    Emitter<ConnectivityState> emit,
  ) async {
    add(ConnectivityChanged(isOnline: await _service.checkConnection()));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
