import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;

import '../core/constants/app_constants.dart';
import '../core/constants/ble_uuids.dart';
import '../domain/entities/accelerometer_data.dart';
import 'models/scanned_device.dart';
import 'services/stream_source_service.dart';

class BluetoothService implements StreamSourceService {
  final StreamController<int> _heartRateController = StreamController<int>.broadcast();
  final StreamController<int> _spo2Controller = StreamController<int>.broadcast();
  final StreamController<AccelerometerData> _accelController = StreamController<AccelerometerData>.broadcast();
  final StreamController<int> _stepCountController = StreamController<int>.broadcast();
  final StreamController<bool> _fallController = StreamController<bool>.broadcast();
  final StreamController<int> _batteryController = StreamController<int>.broadcast();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();
  final StreamController<List<ScannedDevice>> _scanResultsController = StreamController<List<ScannedDevice>>.broadcast();

  final Map<fbp.DeviceIdentifier, fbp.ScanResult> _scanResultMap = <fbp.DeviceIdentifier, fbp.ScanResult>{};
  final List<StreamSubscription<dynamic>> _subscriptions = <StreamSubscription<dynamic>>[];
  fbp.BluetoothDevice? _connectedDevice;
  bool _isScanning = false;

  Stream<List<ScannedDevice>> get scanResultsStream => _scanResultsController.stream;
  bool get isScanning => _isScanning;
  fbp.BluetoothDevice? get connectedDevice => _connectedDevice;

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
    if (_subscriptions.isNotEmpty) {
      return;
    }

    _subscriptions.add(
      fbp.FlutterBluePlus.scanResults.listen((results) {
        for (final result in results) {
          _scanResultMap[result.device.remoteId] = result;
        }
        _emitScanResults();
      }),
    );

    _subscriptions.add(
      fbp.FlutterBluePlus.isScanning.listen((value) {
        _isScanning = value;
        _emitScanResults();
      }),
    );

    await startScan();
  }

  Future<void> startScan() async {
    await fbp.FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 6),
      androidUsesFineLocation: true,
    );
  }

  Future<void> stopScan() async {
    await fbp.FlutterBluePlus.stopScan();
  }

  Future<void> connect(ScannedDevice scannedDevice) async {
    final entry = _scanResultMap.entries.where((e) => e.key.str == scannedDevice.id).toList();
    if (entry.isEmpty) {
      return;
    }

    final device = entry.first.value.device;
    await stopScan();
    await device.connect(timeout: const Duration(seconds: 15));
    _connectedDevice = device;
    _connectionController.add(true);
    await _subscribeToDevice(device);
    _emitScanResults();
  }

  Future<void> disconnect() async {
    final device = _connectedDevice;
    if (device != null) {
      await device.disconnect();
    }
    _connectedDevice = null;
    _connectionController.add(false);
    _emitScanResults();
    await startScan();
  }

  Future<void> _subscribeToDevice(fbp.BluetoothDevice device) async {
    _subscriptions.add(
      device.connectionState.listen((state) async {
        final connected = state == fbp.BluetoothConnectionState.connected;
        _connectionController.add(connected);
        if (!connected) {
          _connectedDevice = null;
          await startScan();
        }
        _emitScanResults();
      }),
    );

    final services = await device.discoverServices();
    for (final service in services) {
      final serviceId = service.uuid.str.toUpperCase();
      if (serviceId == BleUuids.serviceBattery) {
        await _bindBatteryService(service);
      }
      if (serviceId == BleUuids.serviceHealth) {
        await _bindHealthService(service);
      }
    }
  }

  Future<void> _bindBatteryService(fbp.BluetoothService service) async {
    for (final characteristic in service.characteristics) {
      if (characteristic.uuid.str.toUpperCase() == BleUuids.charBatteryLevel) {
        await characteristic.setNotifyValue(true);
        _subscriptions.add(
          characteristic.onValueReceived.listen((bytes) {
            if (bytes.isNotEmpty) {
              _batteryController.add(bytes.first.clamp(0, 100));
            }
          }),
        );
        final current = await characteristic.read();
        if (current.isNotEmpty) {
          _batteryController.add(current.first.clamp(0, 100));
        }
      }
    }
  }

  Future<void> _bindHealthService(fbp.BluetoothService service) async {
    for (final characteristic in service.characteristics) {
      final charId = characteristic.uuid.str.toUpperCase();
      await characteristic.setNotifyValue(true);
      _subscriptions.add(
        characteristic.onValueReceived.listen((bytes) {
          if (charId == BleUuids.charHeartRate) {
            final hr = _parseInt(bytes);
            if (hr != null) {
              _heartRateController.add(hr);
            }
          } else if (charId == BleUuids.charSpo2) {
            final spo2 = _parseInt(bytes);
            if (spo2 != null) {
              _spo2Controller.add(spo2.clamp(0, 100));
            }
          } else if (charId == BleUuids.charStepCount) {
            final steps = _parseInt(bytes);
            if (steps != null) {
              _stepCountController.add(steps);
            }
          } else if (charId == BleUuids.charFall) {
            final fall = _parseBool(bytes);
            if (fall != null) {
              _fallController.add(fall);
            }
          } else if (charId == BleUuids.charAccel) {
            final accel = _parseAccel(bytes);
            if (accel != null) {
              _accelController.add(accel);
            }
          }
        }),
      );
    }
  }

  int? _parseInt(List<int> bytes) {
    if (bytes.isEmpty) {
      return null;
    }
    if (bytes.length >= 2) {
      return ByteData.sublistView(Uint8List.fromList(bytes)).getUint16(0, Endian.little);
    }
    return bytes.first;
  }

  bool? _parseBool(List<int> bytes) {
    if (bytes.isEmpty) {
      return null;
    }
    return bytes.first > 0;
  }

  AccelerometerData? _parseAccel(List<int> bytes) {
    if (bytes.isEmpty) {
      return null;
    }

    try {
      final text = utf8.decode(bytes);
      final parts = text.split(',');
      if (parts.length == 3) {
        return AccelerometerData(
          x: double.parse(parts[0]),
          y: double.parse(parts[1]),
          z: double.parse(parts[2]),
          timestamp: DateTime.now(),
        );
      }
    } catch (_) {
      // Fallback to binary parsing below.
    }

    if (bytes.length >= 6) {
      final bd = ByteData.sublistView(Uint8List.fromList(bytes));
      return AccelerometerData(
        x: bd.getInt16(0, Endian.little) / 16384,
        y: bd.getInt16(2, Endian.little) / 16384,
        z: bd.getInt16(4, Endian.little) / 16384,
        timestamp: DateTime.now(),
      );
    }
    return null;
  }

  void _emitScanResults() {
    final connectedId = _connectedDevice?.remoteId.str;
    final list = _scanResultMap.values
        .map((result) {
          final name = result.device.platformName;
          return ScannedDevice(
            id: result.device.remoteId.str,
            name: name.isEmpty ? 'Unknown Device' : name,
            rssi: result.rssi,
            isRecognized: name.toUpperCase().startsWith(AppConstants.recognizedDevicePrefix),
            isConnected: result.device.remoteId.str == connectedId,
          );
        })
        .toList()
      ..sort((a, b) {
        if (a.isRecognized != b.isRecognized) {
          return a.isRecognized ? -1 : 1;
        }
        return b.rssi.compareTo(a.rssi);
      });
    _scanResultsController.add(list);
  }

  @override
  Future<void> stop() async {
    await stopScan();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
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
    await _scanResultsController.close();
  }
}
