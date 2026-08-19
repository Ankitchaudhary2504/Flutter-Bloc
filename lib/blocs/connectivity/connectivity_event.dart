part of 'connectivity_bloc.dart';

sealed class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();

  @override
  List<Object?> get props => const [];
}

/// Dispatched once at app start — subscribes to the platform stream and runs
/// the first check.
final class ConnectivityStarted extends ConnectivityEvent {
  const ConnectivityStarted();
}

/// Internal: emitted by the subscription and by the one-shot checks.
final class ConnectivityChanged extends ConnectivityEvent {
  const ConnectivityChanged({required this.isOnline});

  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

/// Fired by the no-internet screen's retry button.
final class ConnectivityRetryRequested extends ConnectivityEvent {
  const ConnectivityRetryRequested();
}
