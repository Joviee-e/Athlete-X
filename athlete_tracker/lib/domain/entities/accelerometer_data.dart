import 'dart:math' as math;

class AccelerometerData {
  const AccelerometerData({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  double get gForce => math.sqrt((x * x) + (y * y) + (z * z));
}
