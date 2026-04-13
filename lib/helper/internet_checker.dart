import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class InternetChecker {
  static final InternetChecker _instance = InternetChecker._internal();
  factory InternetChecker() => _instance;
  InternetChecker._internal();

  final Connectivity _connectivity = Connectivity();

  // 👇 FIXED TYPE (List<ConnectivityResult>)
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  final ValueNotifier<bool> isConnected = ValueNotifier<bool>(true);

  void startListening() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      // results is List<ConnectivityResult>
      if (results.isEmpty || results.first == ConnectivityResult.none) {
        isConnected.value = false;
      } else {
        isConnected.value = true;
      }
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
