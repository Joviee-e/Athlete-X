import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/scanned_device.dart';
import '../providers/live_data_provider.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final live = context.watch<LiveDataProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('SETTINGS', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          _settingTile(Icons.person, 'Athlete Profile', 'Elite Performance Profile'),
          _settingTile(Icons.bluetooth, 'Device Pairing', live.isConnected ? 'ATHLETE device connected' : 'No active BLE connection'),
          _settingTile(Icons.notifications_active, 'Alert Preferences', 'Heart rate, fall, SpO2 alerts enabled'),
          _settingTile(Icons.security, 'Privacy', 'Location sharing with approved contacts'),
          _settingTile(Icons.info_outline, 'About', 'Athlete Tracker v1.0.0'),
          const SizedBox(height: 6),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'BLUETOOTH DEVICES',
                        style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.neonBlue, letterSpacing: 1.4),
                      ),
                    ),
                    if (live.isConnected)
                      TextButton(
                        onPressed: live.disconnect,
                        child: const Text('Disconnect'),
                      )
                    else
                      TextButton(
                        onPressed: live.isScanning ? live.stopScan : live.startScan,
                        child: Text(live.isScanning ? 'Stop Scan' : 'Scan'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (live.scannedDevices.isEmpty)
                  const Text('No devices found yet. Start scan to discover nearby BLE devices.', style: TextStyle(color: AppColors.textMuted))
                else
                  ...live.scannedDevices.map((d) => _deviceTile(context, d, live)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deviceTile(BuildContext context, ScannedDevice device, LiveDataProvider live) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: device.isRecognized ? AppColors.neonGreen.withValues(alpha: 0.65) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            device.isRecognized ? Icons.memory : Icons.bluetooth,
            color: device.isRecognized ? AppColors.neonGreen : AppColors.textPrimary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  '${device.id} • RSSI ${device.rssi}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (device.isRecognized)
            const Text('ATHLETE', style: TextStyle(color: AppColors.neonGreen, fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: device.isConnected ? live.disconnect : () => live.connect(device),
            child: Text(device.isConnected ? 'Disconnect' : 'Connect'),
          ),
        ],
      ),
    );
  }

  Widget _settingTile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.neonBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.neonBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

