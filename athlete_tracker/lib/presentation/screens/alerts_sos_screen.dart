import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/alert_event.dart';
import '../providers/live_data_provider.dart';
import '../widgets/glass_card.dart';

class AlertsSosScreen extends StatelessWidget {
  const AlertsSosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final live = context.watch<LiveDataProvider>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.arrow_back, color: AppColors.textMuted),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ALERTS & SOS',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 30),
                      ),
                    ),
                  ),
                ),
                Icon(Icons.notifications, color: AppColors.textPrimary),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'EMERGENCY ACCESS',
              style: TextStyle(color: AppColors.neonBlue, letterSpacing: 3, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
              decoration: BoxDecoration(
                color: AppColors.neonRed,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonRed.withValues(alpha: 0.35),
                    blurRadius: 26,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'SEND SOS / EMERGENCY\nCONTACT',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 25),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'HOLDING FOR 3 SECONDS TRIGGERS IMMEDIATE RESCUE PROTOCOL',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontStyle: FontStyle.italic, letterSpacing: 1.2),
              ),
            ),
            const SizedBox(height: 18),
            GlassCard(
              glowColor: AppColors.neonBlue,
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: (live.isConnected ? AppColors.neonGreen : AppColors.textMuted).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.shield, color: live.isConnected ? AppColors.neonGreen : AppColors.textMuted, size: 36),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('SYSTEM STATUS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          live.isConnected ? 'Monitoring active - BLE connected' : 'Monitoring active - Mock stream fallback',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.cardSoft,
                    ),
                    child: const Icon(Icons.refresh, color: AppColors.neonBlue),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('CRITICAL ALERTS HISTORY', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700, letterSpacing: 3)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (live.alerts.isEmpty)
              GlassCard(
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: AppColors.neonGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.check, color: AppColors.neonGreen),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'No critical alerts yet. Live monitoring is running.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...live.alerts.take(6).map(_alertCard),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: AppColors.neonBlue),
                      SizedBox(width: 8),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('REAL-TIME LOCATION SHARING', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFB5BDC7), Color(0xFF8794A5)],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColors.neonBlue,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonBlue.withValues(alpha: 0.5),
                              blurRadius: 18,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          live.isConnected ? 'ACTIVE TRACKING: COACH, MEDICAL TEAM' : 'TRACKING READY: connect BLE to share live route',
                          style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Text('Manage', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _alertCard(AlertEvent alert) {
    final borderColor = switch (alert.type) {
      AlertType.highHeartRate => AppColors.neonRed,
      AlertType.lowSpo2 => AppColors.neonBlue,
      AlertType.fallDetected => Colors.orange,
    };
    final icon = switch (alert.type) {
      AlertType.highHeartRate => Icons.favorite,
      AlertType.lowSpo2 => Icons.air,
      AlertType.fallDetected => Icons.accessibility_new,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border(left: BorderSide(color: borderColor, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: borderColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: borderColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(alert.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 23))),
                        Text(_timeAgo(alert.timestamp), style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(alert.message, style: const TextStyle(color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime timestamp) {
    final d = DateTime.now().difference(timestamp);
    if (d.inSeconds < 60) {
      return '${d.inSeconds}s AGO';
    }
    if (d.inMinutes < 60) {
      return '${d.inMinutes}M AGO';
    }
    return '${d.inHours}H AGO';
  }
}

