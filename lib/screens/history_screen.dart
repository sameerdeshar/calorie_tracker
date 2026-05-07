import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/food_entry.dart';
import '../models/nutrition.dart';
import '../providers/health_provider.dart';
import '../theme.dart';
import '../widgets/food_entry_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Map<DateTime, Nutrition> _weeklyData = {};
  List<FoodEntry> _allEntries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<HealthProvider>();
    final weekly = await provider.getWeeklyData();
    final all = await provider.getAllEntries();
    if (mounted) {
      setState(() {
        _weeklyData = weekly;
        _allEntries = all;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History & Insights')),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                children: [
                  _buildWeeklyChart(),
                  const SizedBox(height: 24),
                  _buildWeeklyStats(),
                  const SizedBox(height: 24),
                  _buildRecentEntries(),
                ],
              ),
            ),
    );
  }

  Widget _buildWeeklyChart() {
    final spots = _weeklyData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxCalories = spots.isEmpty
        ? 2000.0
        : spots
            .map((e) => e.value.calories)
            .reduce((a, b) => a > b ? a : b)
            .clamp(100, double.infinity);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7-Day Calorie Intake',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxCalories * 1.3,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.primary,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${rod.toY.toInt()} kcal',
                        const TextStyle(color: Colors.white, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= spots.length) {
                          return const SizedBox();
                        }
                        final date = spots[value.toInt()].key;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            DateFormat('E').format(date),
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMed,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxCalories / 4,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: spots.asMap().entries.map((e) {
                  final isToday = DateUtils.isSameDay(e.value.key, DateTime.now());
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value.calories,
                        color: isToday ? AppColors.primary : AppColors.primary.withOpacity(0.4),
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyStats() {
    final totals = _weeklyData.values.fold(
      Nutrition.zero,
      (t, n) => t + n,
    );
    final days = _weeklyData.values.where((n) => n.calories > 0).length;
    final avgCals = days > 0 ? totals.calories / days : 0;

    return Row(
      children: [
        _statCard('Avg/Day', '${avgCals.toInt()} kcal',
            Icons.trending_up, AppColors.primary),
        const SizedBox(width: 12),
        _statCard('Protein', '${(totals.protein / 7).toStringAsFixed(0)}g/day',
            Icons.fitness_center, AppColors.proteinColor),
        const SizedBox(width: 12),
        _statCard('Streak', '${_calculateStreak()} days',
            Icons.local_fire_department, AppColors.calorieText),
      ],
    );
  }

  int _calculateStreak() {
    int streak = 0;
    for (int i = 0; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final key = DateTime(date.year, date.month, date.day);
      if ((_weeklyData[key]?.calories ?? 0) > 0) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentEntries() {
    if (_allEntries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.history, size: 48, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(
                'No food logged yet',
                style: TextStyle(color: AppColors.textMed),
              ),
            ],
          ),
        ),
      );
    }

    final grouped = <String, List<FoodEntry>>{};
    for (final entry in _allEntries.take(50)) {
      final key = DateFormat('EEEE, MMM d').format(entry.timestamp);
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Entries',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        ...grouped.entries.map((group) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    group.key,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMed,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    children: group.value.asMap().entries.map((e) {
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: FoodEntryTile(entry: e.value),
                          ),
                          if (e.key < group.value.length - 1)
                            const Divider(height: 1, indent: 16, endIndent: 16),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            )),
      ],
    );
  }
}

