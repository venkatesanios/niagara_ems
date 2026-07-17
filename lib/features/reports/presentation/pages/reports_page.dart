import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reports & Analytics', 
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildReportCard(context, 'Productivity', _buildBarChart(context))),
                const SizedBox(width: 20),
                Expanded(child: _buildReportCard(context, 'Task Completion', _buildPieChart(context))),
              ],
            ),
            const SizedBox(height: 24),
            _buildReportCard(context, 'Sprint Burndown', _buildLineChart(context), height: 400),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, String title, Widget chart, {double height = 300}) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title, 
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(height: height - 80, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barColor = isDark ? AppColors.jiraBlueLight : AppColors.primary;

    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barGroups: [
          BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: barColor)]),
          BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: barColor)]),
          BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: barColor)]),
          BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: barColor)]),
          BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 13, color: barColor)]),
        ],
      ),
    );
  }

  Widget _buildPieChart(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(value: 40, color: AppColors.success, title: 'Done', radius: 50, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 30, color: isDark ? AppColors.jiraBlueLight : AppColors.primary, title: 'Active', radius: 50, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 15, color: AppColors.warning, title: 'Review', radius: 50, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 15, color: AppColors.error, title: 'Bugs', radius: 50, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildLineChart(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: true, border: Border.all(color: theme.dividerColor)),
        lineBarsData: [
          LineChartBarData(
            spots: [
              const FlSpot(0, 20),
              const FlSpot(1, 18),
              const FlSpot(2, 15),
              const FlSpot(3, 10),
              const FlSpot(4, 8),
              const FlSpot(5, 3),
              const FlSpot(6, 0),
            ],
            isCurved: true,
            color: isDark ? AppColors.jiraBlueLight : AppColors.primary,
            barWidth: 4,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
