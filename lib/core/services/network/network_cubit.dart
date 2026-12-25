import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

part 'network_state.dart';

@singleton
class NetworkCubit extends Cubit<NetworkState> {
  final Connectivity _connectivity = Connectivity();

  bool isListenerActive = false;

  NetworkCubit() : super(NetworkConnected()) {
    _initializeConnectivity();

    _connectivity.onConnectivityChanged.listen((event) {
      if (event.contains(ConnectivityResult.none)) {
        emit(NetworkDisconnected());
      } else {
        emit(NetworkConnected());
      }
    });
  }

  Future<void> _initializeConnectivity() async {
    final List<ConnectivityResult> connectivityResult =
        await (Connectivity().checkConnectivity());

    if (connectivityResult.contains(ConnectivityResult.none)) {
      emit(NetworkDisconnected());
    } else {
      emit(NetworkConnected());
    }
  }

  void activateListener() {
    isListenerActive = true;
  }

  void deactivateListener() {
    isListenerActive = false;
  }
}
