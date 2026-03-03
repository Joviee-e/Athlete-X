class BleUuids {
  // Standard Battery Service (0x180F) and Battery Level Characteristic (0x2A19)
  static const String serviceBattery = '0000180F-0000-1000-8000-00805F9B34FB';
  static const String charBatteryLevel = '00002A19-0000-1000-8000-00805F9B34FB';

  // Placeholder custom UUIDs for athlete hardware integration.
  static const String serviceHealth = '11111111-2222-3333-4444-555555555555';
  static const String charHeartRate = '11111111-2222-3333-4444-555555555556';
  static const String charSpo2 = '11111111-2222-3333-4444-555555555557';
  static const String charAccel = '11111111-2222-3333-4444-555555555558';
  static const String charFall = '11111111-2222-3333-4444-555555555559';
  static const String charStepCount = '11111111-2222-3333-4444-555555555560';
}
