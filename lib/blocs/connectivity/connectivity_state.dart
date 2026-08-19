part of 'connectivity_bloc.dart';

enum ConnectivityStatus { online, offline }

final class ConnectivityState extends Equatable {
  const ConnectivityState._(this.status);

  const ConnectivityState.online() : this._(ConnectivityStatus.online);
  const ConnectivityState.offline() : this._(ConnectivityStatus.offline);

  final ConnectivityStatus status;

  bool get isOnline => status == ConnectivityStatus.online;
  bool get isOffline => status == ConnectivityStatus.offline;

  @override
  List<Object?> get props => [status];
}
