class ScannedDevice {
  const ScannedDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.isRecognized,
    required this.isConnected,
  });

  final String id;
  final String name;
  final int rssi;
  final bool isRecognized;
  final bool isConnected;
}
