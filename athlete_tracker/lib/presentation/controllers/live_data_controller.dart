import 'dart:async';
import 'dart:collection';

import '../../core/constants/alert_thresholds.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/rolling_buffer.dart';
import '../../data/bluetooth_service.dart';
import '../../data/models/scanned_device.dart';
import '../../data/mock_stream_service.dart';
import '../../domain/entities/accelerometer_data.dart';
import '../../domain/entities/alert_event.dart';

class LiveDataController {
  LiveDataController({
    required BluetoothService bluetoothService,
    required MockStreamService mockStreamService,
  })  : _bluetoothService = bluetoothService,
        _mockService = mockStreamService;

  final BluetoothService _bluetoothService;
  final MockStreamService _mockService;

  final StreamController<int> _heartRateController = StreamController<int>.broadcast();
  final StreamController<int> _spo2Controller = StreamController<int>.broadcast();
  final StreamController<AccelerometerData> _accelerometerController = StreamController<AccelerometerData>.broadcast();
  final StreamController<int> _stepCountController = StreamController<int>.broadcast();
  final StreamController<bool> _fallDetectionController = StreamController<bool>.broadcast();
  final StreamController<int> _batteryController = StreamController<int>.broadcast();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();
  final StreamController<List<AlertEvent>> _alertsController = StreamController<List<AlertEvent>>.broadcast();

  final List<StreamSubscription<dynamic>> _subscriptions = <StreamSubscription<dynamic>>[];
  final RollingBuffer<double> _heartRateBuffer = RollingBuffer<double>(AppConstants.graphRollingSeconds);
  final RollingBuffer<double> _spo2Buffer = RollingBuffer<double>(AppConstants.graphRollingSeconds);
  final RollingBuffer<double> _accelBuffer = RollingBuffer<double>(AppConstants.graphRollingSeconds);
  final List<AlertEvent> _alerts = <AlertEvent>[];

  DateTime _lastBtHeartRate = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBtSpo2 = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBtAccel = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBtStep = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBtFall = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBtBattery = DateTime.fromMillisecondsSinceEpoch(0);

  bool _isDeviceConnected = false;

  Stream<int> get heartRateStream => _heartRateController.stream;
  Stream<int> get spo2Stream => _spo2Controller.stream;
  Stream<AccelerometerData> get accelerometerStream => _accelerometerController.stream;
  Stream<int> get stepCountStream => _stepCountController.stream;
  Stream<bool> get fallDetectionStream => _fallDetectionController.stream;
  Stream<int> get deviceBatteryStream => _batteryController.stream;
  Stream<bool> get deviceConnectionStream => _connectionController.stream;
  Stream<List<AlertEvent>> get alertsStream => _alertsController.stream;

  Stream<List<ScannedDevice>> get scanResultsStream => _bluetoothService.scanResultsStream;
  bool get isScanning => _bluetoothService.isScanning;

  UnmodifiableListView<double> get heartRateHistory => UnmodifiableListView<double>(_heartRateBuffer.items);
  UnmodifiableListView<double> get spo2History => UnmodifiableListView<double>(_spo2Buffer.items);
  UnmodifiableListView<double> get accelGForceHistory => UnmodifiableListView<double>(_accelBuffer.items);
  UnmodifiableListView<AlertEvent> get alerts => UnmodifiableListView<AlertEvent>(_alerts);

  Future<void> initialize() async {
    await _bluetoothService.start();
    await _mockService.start();

    _subscriptions.add(
      _bluetoothService.connectionStream.listen((connected) {
        _isDeviceConnected = connected;
        _connectionController.add(connected);
      }),
    );

    _subscriptions.add(_bluetoothService.heartRateStream.listen((value) {
      _lastBtHeartRate = DateTime.now();
      _pushHeartRate(value);
    }));
    _subscriptions.add(_bluetoothService.spo2Stream.listen((value) {
      _lastBtSpo2 = DateTime.now();
      _pushSpo2(value);
    }));
    _subscriptions.add(_bluetoothService.accelerometerStream.listen((value) {
      _lastBtAccel = DateTime.now();
      _pushAccelerometer(value);
    }));
    _subscriptions.add(_bluetoothService.stepCountStream.listen((value) {
      _lastBtStep = DateTime.now();
      _stepCountController.add(value);
    }));
    _subscriptions.add(_bluetoothService.fallDetectionStream.listen((value) {
      _lastBtFall = DateTime.now();
      _pushFall(value);
    }));
    _subscriptions.add(_bluetoothService.batteryLevelStream.listen((value) {
      _lastBtBattery = DateTime.now();
      _batteryController.add(value);
    }));

    _subscriptions.add(_mockService.heartRateStream.listen((value) {
      if (_shouldUseMock(_lastBtHeartRate)) {
        _pushHeartRate(value);
      }
    }));
    _subscriptions.add(_mockService.spo2Stream.listen((value) {
      if (_shouldUseMock(_lastBtSpo2)) {
        _pushSpo2(value);
      }
    }));
    _subscriptions.add(_mockService.accelerometerStream.listen((value) {
      if (_shouldUseMock(_lastBtAccel)) {
        _pushAccelerometer(value);
      }
    }));
    _subscriptions.add(_mockService.stepCountStream.listen((value) {
      if (_shouldUseMock(_lastBtStep)) {
        _stepCountController.add(value);
      }
    }));
    _subscriptions.add(_mockService.fallDetectionStream.listen((value) {
      if (_shouldUseMock(_lastBtFall)) {
        _pushFall(value);
      }
    }));
    _subscriptions.add(_mockService.batteryLevelStream.listen((value) {
      if (_shouldUseMock(_lastBtBattery)) {
        _batteryController.add(value);
      }
    }));
  }

  bool _shouldUseMock(DateTime lastBtTimestamp) {
    if (!_isDeviceConnected) {
      return true;
    }
    return DateTime.now().difference(lastBtTimestamp) > const Duration(seconds: 3);
  }

  void _pushHeartRate(int value) {
    _heartRateBuffer.add(value.toDouble());
    _heartRateController.add(value);
    if (value > AlertThresholds.highHeartRateBpm) {
      _addAlert(
        AlertType.highHeartRate,
        'High Heart Rate Warning',
        'Live stream detected $value BPM (threshold ${AlertThresholds.highHeartRateBpm}).',
      );
    }
  }

  void _pushSpo2(int value) {
    _spo2Buffer.add(value.toDouble());
    _spo2Controller.add(value);
    if (value < AlertThresholds.lowSpo2Percent) {
      _addAlert(
        AlertType.lowSpo2,
        'Low Oxygen Saturation',
        'Live stream detected $value% SpO2 (threshold ${AlertThresholds.lowSpo2Percent}%).',
      );
    }
  }

  void _pushAccelerometer(AccelerometerData value) {
    _accelBuffer.add(value.gForce);
    _accelerometerController.add(value);
    if (value.gForce > AlertThresholds.fallSpikeG) {
      _addAlert(
        AlertType.fallDetected,
        'Fall Detected',
        'Acceleration spike reached ${value.gForce.toStringAsFixed(2)}g.',
      );
      _fallDetectionController.add(true);
    } else {
      _fallDetectionController.add(false);
    }
  }

  void _pushFall(bool value) {
    _fallDetectionController.add(value);
    if (value) {
      _addAlert(
        AlertType.fallDetected,
        'Fall Detected',
        'Fall flag received from live stream notification.',
      );
    }
  }

  void _addAlert(AlertType type, String title, String message) {
    final now = DateTime.now();
    final hasRecentDuplicate = _alerts.any(
      (a) => a.type == type && now.difference(a.timestamp) < const Duration(seconds: 20),
    );
    if (hasRecentDuplicate) {
      return;
    }
    _alerts.insert(
      0,
      AlertEvent(
        type: type,
        title: title,
        message: message,
        timestamp: now,
      ),
    );
    if (_alerts.length > 25) {
      _alerts.removeLast();
    }
    _alertsController.add(List<AlertEvent>.unmodifiable(_alerts));
  }

  Future<void> startScan() => _bluetoothService.startScan();
  Future<void> stopScan() => _bluetoothService.stopScan();
  Future<void> connect(ScannedDevice device) => _bluetoothService.connect(device);
  Future<void> disconnect() => _bluetoothService.disconnect();

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _bluetoothService.dispose();
    await _mockService.dispose();
    await _heartRateController.close();
    await _spo2Controller.close();
    await _accelerometerController.close();
    await _stepCountController.close();
    await _fallDetectionController.close();
    await _batteryController.close();
    await _connectionController.close();
    await _alertsController.close();
  }
}
