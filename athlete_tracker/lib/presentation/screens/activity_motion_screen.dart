import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../providers/live_data_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_card.dart';

class ActivityMotionScreen extends StatelessWidget {
  const ActivityMotionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final live = context.watch<LiveDataProvider>();
    final accel = live.accelerometerData;
    final gForce = accel.gForce;
    final stepsProgress = (live.stepCount / 10000).clamp(0, 1).toDouble();
    final history = live.accelerometerHistory;
    final spots = List<FlSpot>.generate(
      history.length,
      (index) => FlSpot(index.toDouble(), history[index]),
    );
    final minY = history.isEmpty ? 0.7 : history.reduce((a, b) => a < b ? a : b) - 0.2;
    final maxY = history.isEmpty ? 2.3 : history.reduce((a, b) => a > b ? a : b) + 0.2;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu, color: AppColors.textPrimary),
                const Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ACTIVITY & MOTION',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
                      ),
                    ),
                  ),
                ),
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.card,
                      child: Icon(Icons.person, color: AppColors.neonBlue),
                    ),
                    Positioned(
                      right: 1,
                      top: 1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: live.isConnected ? AppColors.neonGreen : AppColors.textMuted,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    child: _TitleValueCard(
                      icon: Icons.directions_run,
                      title: 'Activity Type',
                      value: gForce > 1.8 ? 'Running' : 'Walk/Jog',
                      subtitle: live.isConnected ? 'From Device' : 'From Mock Stream',
                      accent: AppColors.neonGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    child: _TitleValueCard(
                      icon: Icons.shield,
                      title: 'Fall Status',
                      value: live.fallDetected ? 'Fall\nDetected' : 'No Fall\nDetected',
                      subtitle: live.fallDetected ? 'Alert Triggered' : 'System Active',
                      accent: live.fallDetected ? AppColors.neonRed : AppColors.neonGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('LIVE ACCELEROMETER', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      ),
                      MetricTag(label: 'X: ${accel.x.toStringAsFixed(2)}', color: AppColors.neonBlue),
                      const SizedBox(width: 8),
                      MetricTag(label: 'Y: ${accel.y.toStringAsFixed(2)}', color: AppColors.neonGreen),
                      const SizedBox(width: 8),
                      MetricTag(label: 'Z: ${accel.z.toStringAsFixed(2)}', color: AppColors.textMuted),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: gForce.toStringAsFixed(2), style: const TextStyle(fontSize: 50, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const TextSpan(text: ' g-force', style: TextStyle(fontSize: 24, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      duration: const Duration(milliseconds: 320),
                      LineChartData(
                        backgroundColor: AppColors.cardSoft.withValues(alpha: 0.35),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 5,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx == AppConstants.graphRollingSeconds - 1) {
                                  return const Text('Now', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w600));
                                }
                                if (idx % 5 == 0) {
                                  return Text('-${AppConstants.graphRollingSeconds - idx}s', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600));
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: AppColors.neonBlue,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.neonBlue.withValues(alpha: 0.12),
                            ),
                          ),
                        ],
                        minX: 0,
                        maxX: (AppConstants.graphRollingSeconds - 1).toDouble(),
                        minY: minY,
                        maxY: maxY,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('STEP COUNT', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1)),
                      Spacer(),
                      Icon(Icons.directions_walk, color: AppColors.neonBlue),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: _formatSteps(live.stepCount), style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const TextSpan(text: ' / 10,000', style: TextStyle(fontSize: 34, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 500),
                      tween: Tween(begin: 0, end: stepsProgress),
                      builder: (context, value, _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 14,
                          backgroundColor: AppColors.cardSoft,
                          color: AppColors.neonBlue,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.neonGreen),
                      const SizedBox(width: 8),
                      Text('${(stepsProgress * 100).toStringAsFixed(0)}% of daily goal reached', style: const TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Expanded(
                        child: Text('ORIENTATION INDICATOR', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1)),
                      ),
                      Icon(Icons.threesixty, color: AppColors.neonBlue),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: _tiltDial('TILT X', angle: accel.x * 30, color: AppColors.neonBlue)),
                      Expanded(child: _tiltDial('TILT Y', angle: accel.y * 30, color: AppColors.neonGreen)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Roll: ${(accel.x * 20).toStringAsFixed(0)}°', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.neonBlue)),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Pitch: ${(accel.y * 20).toStringAsFixed(0)}°', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.neonGreen)),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Yaw: ${(accel.z * 20).toStringAsFixed(1)}°', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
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

  Widget _tiltDial(String title, {required double angle, required Color color}) {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: Transform.rotate(
              angle: angle * 3.14 / 180,
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _TitleValueCard extends StatelessWidget {
  const _TitleValueCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.neonBlue, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(title.toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1))),
          ],
        ),
        const SizedBox(height: 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.circle, size: 10, color: accent),
            const SizedBox(width: 6),
            Expanded(child: Text(subtitle, style: TextStyle(color: accent, fontWeight: FontWeight.w600))),
          ],
        )
      ],
    );
  }
}

