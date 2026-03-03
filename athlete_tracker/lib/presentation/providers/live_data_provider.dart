import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/bluetooth_service.dart';
import '../../data/models/scanned_device.dart';
import '../../data/mock_stream_service.dart';
import '../../domain/entities/accelerometer_data.dart';
import '../../domain/entities/alert_event.dart';
import '../controllers/live_data_controller.dart';

class LiveDataProvider extends ChangeNotifier {
  LiveDataProvider()
      : _controller = LiveDataController(
          bluetoothService: BluetoothService(),
          mockStreamService: MockStreamService(),
        );

  final LiveDataController _controller;
  final List<StreamSubscription<dynamic>> _subscriptions = <StreamSubscription<dynamic>>[];

  int heartRate = 0;
  int spo2 = 0;
  AccelerometerData accelerometerData = AccelerometerData(x: 0, y: 0, z: 1, timestamp: DateTime.now());
  int stepCount = 0;
  bool fallDetected = false;
  int batteryLevel = 0;
  bool isConnected = false;
  bool isScanning = false;
  List<ScannedDevice> scannedDevices = <ScannedDevice>[];
  List<AlertEvent> alerts = <AlertEvent>[];

  List<double> get heartRateHistory => _controller.heartRateHistory;
  List<double> get spo2History => _controller.spo2History;
  List<double> get accelerometerHistory => _controller.accelGForceHistory;

  Future<void> initialize() async {
    await _controller.initialize();
    _subscriptions.add(_controller.heartRateStream.listen((value) {
      heartRate = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.spo2Stream.listen((value) {
      spo2 = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.accelerometerStream.listen((value) {
      accelerometerData = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.stepCountStream.listen((value) {
      stepCount = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.fallDetectionStream.listen((value) {
      fallDetected = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.deviceBatteryStream.listen((value) {
      batteryLevel = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.deviceConnectionStream.listen((value) {
      isConnected = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.alertsStream.listen((value) {
      alerts = value;
      notifyListeners();
    }));
    _subscriptions.add(_controller.scanResultsStream.listen((value) {
      scannedDevices = value;
      isScanning = _controller.isScanning;
      notifyListeners();
    }));
  }

  Future<void> startScan() async {
    await _controller.startScan();
    isScanning = true;
    notifyListeners();
  }

  Future<void> stopScan() async {
    await _controller.stopScan();
    isScanning = false;
    notifyListeners();
  }

  Future<void> connect(ScannedDevice device) => _controller.connect(device);
  Future<void> disconnect() => _controller.disconnect();

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_controller.dispose());
    super.dispose();
  }
}
