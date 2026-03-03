import '../../domain/entities/accelerometer_data.dart';

abstract class StreamSourceService {
  Stream<int> get heartRateStream;
  Stream<int> get spo2Stream;
  Stream<AccelerometerData> get accelerometerStream;
  Stream<int> get stepCountStream;
  Stream<bool> get fallDetectionStream;
  Stream<int> get batteryLevelStream;
  Stream<bool> get connectionStream;

  Future<void> start();
  Future<void> stop();
}
