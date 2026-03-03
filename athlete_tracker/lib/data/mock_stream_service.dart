import 'dart:async';
import 'dart:math' as math;

import '../core/constants/app_constants.dart';
import '../domain/entities/accelerometer_data.dart';
import 'services/stream_source_service.dart';

class MockStreamService implements StreamSourceService {
  final StreamController<int> _heartRateController = StreamController<int>.broadcast();
  final StreamController<int> _spo2Controller = StreamController<int>.broadcast();
  final StreamController<AccelerometerData> _accelController = StreamController<AccelerometerData>.broadcast();
  final StreamController<int> _stepCountController = StreamController<int>.broadcast();
  final StreamController<bool> _fallController = StreamController<bool>.broadcast();
  final StreamController<int> _batteryController = StreamController<int>.broadcast();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();

  Timer? _timer;
  final math.Random _random = math.Random();

  int _heartRate = 118;
  int _spo2 = 98;
  int _steps = 8500;
  int _battery = 95;
  bool _fall = false;

  @override
  Stream<int> get heartRateStream => _heartRateController.stream;

  @override
  Stream<int> get spo2Stream => _spo2Controller.stream;

  @override
  Stream<AccelerometerData> get accelerometerStream => _accelController.stream;

  @override
  Stream<int> get stepCountStream => _stepCountController.stream;

  @override
  Stream<bool> get fallDetectionStream => _fallController.stream;

  @override
  Stream<int> get batteryLevelStream => _batteryController.stream;

  @override
  Stream<bool> get connectionStream => _connectionController.stream;

  @override
  Future<void> start() async {
    if (_timer != null) {
      return;
    }
    _connectionController.add(false);
    _emitTick();
    _timer = Timer.periodic(
      const Duration(seconds: AppConstants.streamTickSeconds),
      (_) => _emitTick(),
    );
  }

  void _emitTick() {
    _heartRate = (_heartRate + _random.nextInt(11) - 5).clamp(90, 188);
    _spo2 = (_spo2 + _random.nextInt(5) - 2).clamp(90, 100);
    _steps += _random.nextInt(26);
    _battery = (_battery - (_random.nextDouble() < 0.12 ? 1 : 0)).clamp(30, 100);

    final baseX = (_random.nextDouble() * 1.2) - 0.6;
    final baseY = (_random.nextDouble() * 1.2) - 0.6;
    final baseZ = 1.0 + ((_random.nextDouble() * 0.7) - 0.35);
    final spike = _random.nextDouble() < 0.05;
    final spikeBoost = spike ? 2.1 + _random.nextDouble() : 0.0;
    _fall = spike;

    final data = AccelerometerData(
      x: baseX + spikeBoost,
      y: baseY + (spike ? (1.8 + _random.nextDouble()) : 0),
      z: baseZ + (spike ? (1.2 + _random.nextDouble()) : 0),
      timestamp: DateTime.now(),
    );

    _heartRateController.add(_heartRate);
    _spo2Controller.add(_spo2);
    _accelController.add(data);
    _stepCountController.add(_steps);
    _fallController.add(_fall);
    _batteryController.add(_battery);
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    await stop();
    await _heartRateController.close();
    await _spo2Controller.close();
    await _accelController.close();
    await _stepCountController.close();
    await _fallController.close();
    await _batteryController.close();
    await _connectionController.close();
  }
}
