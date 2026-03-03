enum AlertType { highHeartRate, lowSpo2, fallDetected }

class AlertEvent {
  const AlertEvent({
    required this.type,
    required this.title,
    required this.message,
    required this.timestamp,
  });

  final AlertType type;
  final String title;
  final String message;
  final DateTime timestamp;
}
