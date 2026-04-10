import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/features/technician/earnings/earnings_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (context) => EarningsCubit()..load(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.earningsTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        body: BlocBuilder<EarningsCubit, EarningsState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.earningsDemoNote, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                Text(l10n.dailyRevenue, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: _BarChart(points: state.daily),
                ),
                const SizedBox(height: 24),
                Text(l10n.weeklyRevenue, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: _BarChart(points: state.weekly, dense: true),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.points, this.dense = false});

  final List<EarningsPoint> points;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    final maxY = points.map((e) => e.amount).reduce((a, b) => a > b ? a : b) * 1.15;
    return BarChart(
      BarChartData(
        maxY: maxY > 0 ? maxY : 1,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: dense ? 22 : 28,
              getTitlesWidget: (v, m) {
                final i = v.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(points[i].label, style: Theme.of(context).textTheme.labelSmall),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (v, m) => Text(
                v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : '${v.toInt()}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY > 0 ? maxY / 4 : 1,
        ),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].amount,
                  width: dense ? 14 : 18,
                  borderRadius: BorderRadius.circular(6),
                  color: AppTheme.brand,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

