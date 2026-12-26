import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../state/app_controller.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  final AppController controller;

  const AnalyticsDashboardScreen({super.key, required this.controller});

  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  String _period = '28d';

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final a = widget.controller.analytics;

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: widget.controller.navigateBack),
        title: const Text('Creator Analytics', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Wrap(
            spacing: 8,
            children: ['7d', '28d', '90d', 'all'].map((p) {
              return ChoiceChip(
                label: Text(p.toUpperCase()),
                selected: _period == p,
                onSelected: (_) {
                  setState(() => _period = p);
                  widget.controller.refreshAnalytics(period: p);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _StatCard('Total Views', TimeFormatter.formatCount(a.totalViews), Icons.visibility_rounded, c.primaryBlue),
              _StatCard('Reach', TimeFormatter.formatCount(a.totalReach), Icons.public_rounded, c.accentBlue),
              _StatCard('Engagement', TimeFormatter.formatCount(a.totalEngagement), Icons.favorite_rounded, c.likeRed),
              _StatCard('Earnings', '\$${a.estimatedEarnings.toStringAsFixed(2)}', Icons.attach_money_rounded, c.successText),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            height: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Views Trend', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary)),
                const SizedBox(height: 12),
                Expanded(
                  child: a.viewsSeries.isEmpty
                      ? Center(child: Text('No time-series data for this period.', style: TextStyle(color: c.textMuted)))
                      : LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: c.primaryBlue,
                                barWidth: 3,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: c.primaryBlue.withValues(alpha: 0.18),
                                ),
                                spots: List.generate(
                                  a.viewsSeries.length,
                                  (i) => FlSpot(i.toDouble(), a.viewsSeries[i].value),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.textPrimary)),
          Text(label, style: TextStyle(fontSize: 12, color: c.textSecondary)),
        ],
      ),
    );
  }
}
