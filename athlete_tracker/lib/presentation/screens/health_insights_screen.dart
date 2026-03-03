import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../providers/live_data_provider.dart';
import '../widgets/glass_card.dart';

class HealthInsightsScreen extends StatelessWidget {
  const HealthInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final live = context.watch<LiveDataProvider>();
    final hrHistory = live.heartRateHistory;
    final spo2History = live.spo2History;
    final hrAvg = hrHistory.isEmpty ? 0 : hrHistory.reduce((a, b) => a + b) / hrHistory.length;
    final spo2Avg = spo2History.isEmpty ? 0 : spo2History.reduce((a, b) => a + b) / spo2History.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.card,
                  child: Icon(Icons.person, color: AppColors.neonBlue),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text('Health Insights', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 28)),
                      ),
                      Text('Elite Performance Profile', style: TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    child: _ScoreCard(
                      title: 'Recovery Score',
                      main: (spo2Avg * 0.9).toStringAsFixed(0),
                      suffix: '/100',
                      hint: '${live.isConnected ? '+' : ''}${(hrAvg / 50).toStringAsFixed(1)}%',
                      hintColor: AppColors.neonGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    child: _ScoreCard(
                      title: 'Fitness Level',
                      main: hrAvg < 120 ? 'Elite' : 'Active',
                      suffix: '',
                      hint: live.isConnected ? 'Device Live' : 'Simulated',
                      hintColor: AppColors.neonGreen,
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
                      const Text('Heart Rate Trend', style: TextStyle(color: AppColors.textMuted, fontSize: 17)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.neonBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text('LAST 20 SEC', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: hrAvg.toStringAsFixed(0), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const TextSpan(text: ' BPM AVG', style: TextStyle(color: AppColors.textMuted, fontSize: 26)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      duration: const Duration(milliseconds: 320),
                      _lineData(
                        values: hrHistory,
                        color: AppColors.neonBlue,
                        minY: 60,
                        maxY: 210,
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
                  Row(
                    children: [
                      const Text('SpO2 History', style: TextStyle(color: AppColors.textMuted, fontSize: 17)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.neonBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text('LAST 20 SEC', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: spo2Avg.toStringAsFixed(1), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const TextSpan(text: '% avg', style: TextStyle(color: AppColors.textMuted, fontSize: 22)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: List<BarChartGroupData>.generate(
                          spo2History.length,
                          (index) => BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: spo2History[index],
                                width: 10,
                                borderRadius: BorderRadius.circular(4),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [AppColors.neonBlue, Color(0xFF223D70)],
                                ),
                              )
                            ],
                          ),
                        ),
                        minY: 80,
                        maxY: 100,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'RECENT ABNORMAL ALERTS',
              style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
            const SizedBox(height: 10),
            GlassCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: (live.alerts.isEmpty ? AppColors.neonGreen : AppColors.neonRed).withValues(alpha: 0.24),
                      child: Icon(live.alerts.isEmpty ? Icons.check : Icons.warning, color: live.alerts.isEmpty ? AppColors.neonGreen : AppColors.neonRed),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      live.alerts.isEmpty ? 'No issues detected' : '${live.alerts.length} active alert(s)',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 30),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      live.alerts.isEmpty
                          ? 'All live vitals are currently within configured baseline.'
                          : live.alerts.first.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _lineData({
    required List<double> values,
    required Color color,
    required double minY,
    required double maxY,
  }) {
    return LineChartData(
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
                return const Text('Now', style: TextStyle(color: AppColors.neonBlue, fontWeight: FontWeight.w700));
              }
              if (idx % 5 == 0) {
                return Text('-${AppConstants.graphRollingSeconds - idx}s', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: List<FlSpot>.generate(values.length, (index) => FlSpot(index.toDouble(), values[index])),
          isCurved: true,
          color: color,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: color.withValues(alpha: 0.08),
          ),
        ),
      ],
      minX: 0,
      maxX: (AppConstants.graphRollingSeconds - 1).toDouble(),
      minY: minY,
      maxY: maxY,
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.title,
    required this.main,
    required this.suffix,
    required this.hint,
    required this.hintColor,
  });

  final String title;
  final String main;
  final String suffix;
  final String hint;
  final Color hintColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 17)),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: main,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    color: title == 'Fitness Level' ? AppColors.neonBlue : AppColors.textPrimary,
                  ),
                ),
                TextSpan(text: suffix, style: const TextStyle(color: AppColors.textMuted, fontSize: 30)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.check_circle, color: hintColor, size: 16),
            const SizedBox(width: 6),
            Expanded(child: Text(hint, style: TextStyle(color: hintColor, fontWeight: FontWeight.w700))),
          ],
        )
      ],
    );
  }
}

