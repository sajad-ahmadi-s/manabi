import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/core/connectivity/connectivity_monitor.dart';

enum ConnectivityStatus { unknown, checking, connected, disconnected }

final class ConnectivityState {
  const ConnectivityState({this.status = ConnectivityStatus.unknown});

  final ConnectivityStatus status;

  bool get isDisconnected => status == ConnectivityStatus.disconnected;

  ConnectivityState copyWith({ConnectivityStatus? status}) =>
      ConnectivityState(status: status ?? this.status);
}

final class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this._monitor) : super(const ConnectivityState()) {
    _subscription = _monitor.statusStream.listen(_setStatus);
  }

  final ConnectivityMonitor _monitor;
  late final StreamSubscription<bool> _subscription;

  Future<bool> check() async {
    emit(state.copyWith(status: ConnectivityStatus.checking));
    final connected = await _monitor.check();
    _setStatus(connected);
    return connected;
  }

  void _setStatus(bool connected) {
    if (isClosed) return;
    // Compare against manual checks as well as events from the monitor.
    final next = connected
        ? ConnectivityStatus.connected
        : ConnectivityStatus.disconnected;
    if (state.status != next) emit(state.copyWith(status: next));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
