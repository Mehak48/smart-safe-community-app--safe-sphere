import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'theme_controller.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  Map<String, int> categoryData = {};
  Map<String, int> severityData = {};

  @override
  void initState() {
    super.initState();
    _loadIncidentData();
  }

  Future<void> _loadIncidentData() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/incidents.json");

    if (!await file.exists()) return;

    final content = await file.readAsString();
    if (content.isEmpty) return;

    final List<dynamic> incidents = json.decode(content);

    final Map<String, int> categories = {};
    final Map<String, int> severities = {};

    for (var incident in incidents) {
      final category = incident['category'] ?? "Other";
      final severity = incident['severity'] ?? "Medium";

      categories[category] = (categories[category] ?? 0) + 1;
      severities[severity] = (severities[severity] ?? 0) + 1;
    }

    setState(() {
      categoryData = categories;
      severityData = severities;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surface,
        title: Text("Crime Analytics", style: TextStyle(color: theme.text)),
        iconTheme: IconThemeData(color: theme.accent),
      ),
      body: categoryData.isEmpty && severityData.isEmpty
          ? Center(
        child: Text(
          "No incidents to show",
          style: TextStyle(color: theme.text),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Incidents by Category", theme),
            const SizedBox(height: 8),
            _chartContainer(
              theme: theme,
              height: 260,
              child: _buildPieChart(theme),
            ),

            const SizedBox(height: 28),

            _sectionTitle("Category-wise Trend", theme),
            const SizedBox(height: 8),
            _chartContainer(
              theme: theme,
              height: 280,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _buildLineChart(theme),
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle("Severity Distribution", theme),
            const SizedBox(height: 8),
            _chartContainer(
              theme: theme,
              height: 280,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _buildBarChart(theme),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, ThemeController theme) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      title,
      style: TextStyle(
        color: theme.text,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    ),
  );

  Widget _chartContainer({
    required ThemeController theme,
    required Widget child,
    double height = 260,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildPieChart(ThemeController theme) {
    if (categoryData.isEmpty) return const SizedBox.shrink();

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.yellow
    ];

    final sections = categoryData.entries.map((e) {
      final index =
          categoryData.keys.toList().indexOf(e.key) % colors.length;
      return PieChartSectionData(
        value: e.value.toDouble(),
        title: "${e.key}\n${e.value}",
        color: colors[index],
        radius: 60,
        titleStyle: TextStyle(color: theme.text, fontSize: 12),
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildLineChart(ThemeController theme) {
    if (categoryData.isEmpty) return const SizedBox.shrink();

    final categories = categoryData.keys.toList();
    final values = categoryData.values.toList();

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: values.reduce((a, b) => a > b ? a : b).toDouble() + 1,

        gridData: FlGridData(show: false),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: 1,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index < 0 || index >= categories.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Transform.rotate(
                    angle: -0.4, // FIX: prevents Harassment & Suspicious overlap
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        color: theme.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        borderData: FlBorderData(show: false),

        lineBarsData: [
          LineChartBarData(
            spots: values
                .asMap()
                .entries
                .map(
                  (e) => FlSpot(
                e.key.toDouble(),
                e.value.toDouble(),
              ),
            )
                .toList(),
            isCurved: true,
            color: theme.accent,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(ThemeController theme) {
    if (severityData.isEmpty) return const SizedBox.shrink();

    final colors = [Colors.green, Colors.yellow, Colors.red];

    final bars = severityData.entries.map((e) {
      final index =
          severityData.keys.toList().indexOf(e.key) % colors.length;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: e.value.toDouble(),
            color: colors[index],
            width: 20,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                final label =
                severityData.keys.elementAt(value.toInt());
                return Text(
                  label,
                  style: TextStyle(
                    color: theme.mutedText,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: bars,
      ),
    );
  }
}
