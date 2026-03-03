import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../providers/live_data_provider.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = context.watch<LiveDataProvider>();
    final connectionLabel = live.isConnected ? 'Device Connected' : 'Mock Stream Active';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _chip(Icons.bluetooth, '$connectionLabel\n${live.isConnected ? "ATHLETE Device" : "Simulated feed"}'),
                ),
                const SizedBox(width: 10),
                _pill(Icons.battery_4_bar, '${live.batteryLevel}%'),
                const SizedBox(width: 10),
                Icon(
                  live.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: live.isConnected ? AppColors.neonGreen : AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = math.min(constraints.maxWidth - 12, 300).clamp(190, 300).toDouble();
                  return AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final glow = 0.28 + (_pulseController.value * 0.25);
                      return Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF040B16),
                          border: Border.all(color: AppColors.neonBlue, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonBlue.withValues(alpha: glow),
                              blurRadius: 36,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.favorite, color: AppColors.neonBlue, size: 52),
                            const SizedBox(height: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${live.heartRate}',
                                  style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const Text('BPM', style: TextStyle(color: AppColors.neonBlue, fontSize: 34)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.circle, size: 12, color: AppColors.neonBlue),
                SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Live Pulse Tracking', style: TextStyle(color: AppColors.textMuted, fontSize: 30)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.monitor_heart_outlined, color: AppColors.neonBlue),
                        const SizedBox(height: 10),
                        const Text('SPO2', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(text: '${live.spo2}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                const TextSpan(text: '%', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: (live.spo2 / 100).clamp(0, 1),
                            minHeight: 8,
                            backgroundColor: const Color(0xFF243B5F),
                            color: AppColors.neonBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    glowColor: AppColors.neonGreen,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.fingerprint, color: AppColors.neonGreen),
                        const SizedBox(height: 10),
                        const Text('SENSOR', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(live.isConnected ? 'Active' : 'Simulated', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w700, color: Color(0xFFA8FFD9))),
                        const SizedBox(height: 10),
                        Text(live.isConnected ? 'BLE stream\ndetected' : 'Mock stream\ndetected', style: const TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.directions_run, color: AppColors.neonBlue),
                            SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Motion Activity', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 32)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('MPU6050 Accelerometer Data', style: TextStyle(color: AppColors.textMuted)),
                        const SizedBox(height: 18),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(_formatSteps(live.stepCount), style: const TextStyle(fontSize: 62, fontWeight: FontWeight.w700)),
                        ),
                        const Text('TOTAL STEPS TODAY', style: TextStyle(color: AppColors.textMuted, letterSpacing: 1.4)),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: AppColors.neonBlue.withValues(alpha: 0.15),
                        border: Border.all(color: AppColors.neonBlue.withValues(alpha: 0.35)),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('High Intensity', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              borderColor: AppColors.neonGreen.withValues(alpha: 0.3),
              glowColor: AppColors.neonGreen,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.neonGreen.withValues(alpha: 0.2),
                    child: const Icon(Icons.person, color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('Athlete Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 38)),
                        ),
                        SizedBox(height: 4),
                        Text('Current Health Profile', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            live.fallDetected ? 'ALERT' : 'NORMAL',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w700,
                              color: live.fallDetected ? AppColors.neonRed : AppColors.neonGreen,
                            ),
                          ),
                        ),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('OPTIMAL RECOVERY', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSteps(int value) {
    final raw = value.toString();
    final regExp = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return raw.replaceAllMapped(regExp, (Match m) => '${m[1]},');
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.neonBlue),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.neonGreen, size: 18),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

