import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:uuid/uuid.dart';
import '../models/nutrition.dart';
import '../models/weight_entry.dart';
import '../providers/health_provider.dart';
import '../theme.dart';
import '../utils/unit_converter.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _weightPeriod = 90; // days
  int _nutritionPeriod = 7; // days
  Map<DateTime, Nutrition> _nutritionData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<HealthProvider>();
    final data = await provider.getNutritionData(_nutritionPeriod);
    if (mounted) {
      setState(() {
        _nutritionData = data;
        _loading = false;
      });
    }
  }

  Future<void> _reloadNutrition(int days) async {
    setState(() {
      _nutritionPeriod = days;
      _loading = true;
    });
    final provider = context.read<HealthProvider>();
    final data = await provider.getNutritionData(days);
    if (mounted) setState(() {
      _nutritionData = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<HealthProvider>(
        builder: (context, provider, _) {
          return SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                children: [
                  _buildSectionTitle('Goal Progress'),
                  const SizedBox(height: 12),
                  _buildPeriodTabs(
                    options: const [
                      (label: '30 days', value: 30),
                      (label: '90 days', value: 90),
                      (label: '6 Months', value: 180),
                      (label: '1 Year', value: 365),
                    ],
                    selected: _weightPeriod,
                    onSelect: (v) => setState(() => _weightPeriod = v),
                  ),
                  const SizedBox(height: 16),
                  _buildWeightChart(provider),
                  const SizedBox(height: 12),
                  _buildAddWeightButton(provider),
                  const SizedBox(height: 24),
                  _buildBmiCard(provider),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Nutritions'),
                  const SizedBox(height: 12),
                  _buildPeriodTabs(
                    options: const [
                      (label: '1 Week', value: 7),
                      (label: '2 Weeks', value: 14),
                      (label: '3 Weeks', value: 21),
                      (label: '1 Month', value: 30),
                    ],
                    selected: _nutritionPeriod,
                    onSelect: _reloadNutrition,
                  ),
                  const SizedBox(height: 16),
                  _buildNutritionStats(),
                  const SizedBox(height: 16),
                  _buildNutritionChart(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // â”€â”€ Section title â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
      ),
    );
  }

  // â”€â”€ Period tabs â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildPeriodTabs({
    required List<({String label, int value})> options,
    required int selected,
    required void Function(int) onSelect,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((o) {
          final isSelected = o.value == selected;
          return GestureDetector(
            onTap: () => onSelect(o.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  if (!isSelected)
                    BoxShadow(
                      color: const Color(0xFF000000).withAlpha(8),
                      blurRadius: 6,
                    ),
                ],
              ),
              child: Text(
                o.label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textMed,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // â”€â”€ Weight chart â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildWeightChart(HealthProvider provider) {
    final entries = provider.weightEntries
        .where((e) => e.date
            .isAfter(DateTime.now().subtract(Duration(days: _weightPeriod))))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (entries.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('âš–ï¸', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 8),
              const Text(
                'No weight logged yet',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Log your weight to see your progress',
                style: TextStyle(color: AppColors.textLight, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    final isMetric = provider.isMetric;
    final spots = entries.asMap().entries.map((e) {
      final w = isMetric ? e.value.weightKg : UnitConverter.kgToLbs(e.value.weightKg);
      return FlSpot(e.key.toDouble(), w);
    }).toList();

    final weights = entries
        .map((e) => isMetric ? e.weightKg : UnitConverter.kgToLbs(e.weightKg))
        .toList();
    final minW = (weights.reduce((a, b) => a < b ? a : b) - 2).floorToDouble();
    final maxW = (weights.reduce((a, b) => a > b ? a : b) + 2).ceilToDouble();
    final latestW = weights.last;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(6),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current: ${isMetric ? latestW.toStringAsFixed(1) : latestW.toStringAsFixed(0)} ${provider.weightUnit}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  fontSize: 15,
                ),
              ),
              if (provider.goalWeightKg != null)
                Text(
                  'Goal: ${provider.formatWeight(provider.goalWeightKg!)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMed,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: minW,
                maxY: maxW,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: AppColors.primary,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withAlpha(40),
                          AppColors.primary.withAlpha(5),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  if (provider.goalWeightKg != null)
                    LineChartBarData(
                      spots: [
                        FlSpot(0, isMetric
                            ? provider.goalWeightKg!
                            : UnitConverter.kgToLbs(provider.goalWeightKg!)),
                        FlSpot((spots.length - 1).toDouble(), isMetric
                            ? provider.goalWeightKg!
                            : UnitConverter.kgToLbs(provider.goalWeightKg!)),
                      ],
                      isCurved: false,
                      color: AppColors.fiberColor.withAlpha(180),
                      barWidth: 1.5,
                      dashArray: [5, 5],
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    ),
                ],
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.border.withAlpha(100),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()} ${provider.weightUnit}',
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: (entries.length / 4).ceilToDouble(),
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx >= entries.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            DateFormat('d MMM').format(entries[idx].date),
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.textLight,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // â”€â”€ Add weight button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildAddWeightButton(HealthProvider provider) {
    return GestureDetector(
      onTap: () => _showLogWeightSheet(provider),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withAlpha(80)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: AppColors.primary, size: 18),
            SizedBox(width: 8),
            Text(
              'Log Today\'s Weight',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogWeightSheet(HealthProvider provider) {
    final controller = TextEditingController();
    final unit = provider.weightUnit;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 20, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Log Weight',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight ($unit)',
                prefixIcon: const Icon(Icons.monitor_weight_outlined),
                suffixText: unit,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final val = double.tryParse(controller.text);
                  if (val == null || val <= 0) return;
                  final kg = provider.toKg(val);
                  provider.addWeightEntry(WeightEntry(
                    id: const Uuid().v4(),
                    weightKg: kg,
                    date: DateTime.now(),
                  ));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Weight logged: ${controller.text} $unit'),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // â”€â”€ BMI card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildBmiCard(HealthProvider provider) {
    final bmi = provider.bmi;
    final category = provider.bmiCategory;
    final color = _bmiColor(bmi);
    final range = UnitConverter.healthyWeightRange(provider.profile.heightCm);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(6),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'BMI',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                bmi.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildBmiGauge(bmi),
          const SizedBox(height: 12),
          Row(
            children: [
              _bmiLegendDot(AppColors.bmiUnderweight, 'Underweight\n< 18.5'),
              _bmiLegendDot(AppColors.bmiNormal, 'Normal\n18.5â€“25'),
              _bmiLegendDot(AppColors.bmiOverweight, 'Overweight\n25â€“30'),
              _bmiLegendDot(AppColors.bmiObese, 'Obese\nâ‰¥ 30'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _healthInfo('Healthy range',
                    '${provider.formatWeight(range.min)} â€“ ${provider.formatWeight(range.max)}'),
                _healthInfo('Height', provider.formatHeight(provider.profile.heightCm)),
                _healthInfo('Weight',
                    provider.formatWeight(provider.profile.weightKg)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return AppColors.bmiUnderweight;
    if (bmi < 25) return AppColors.bmiNormal;
    if (bmi < 30) return AppColors.bmiOverweight;
    return AppColors.bmiObese;
  }

  Widget _buildBmiGauge(double bmi) {
    const minBmi = 10.0;
    const maxBmi = 40.0;
    final progress = ((bmi - minBmi) / (maxBmi - minBmi)).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Container(
            height: 12,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.bmiUnderweight,
                  AppColors.bmiNormal,
                  AppColors.bmiOverweight,
                  AppColors.bmiObese,
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Positioned(
            left: MediaQuery.of(context).size.width * progress * 0.78,
            top: 0,
            bottom: 0,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 2)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bmiLegendDot(Color color, String label) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 3, right: 4),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.textMed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _healthInfo(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: AppColors.textDark,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textLight),
        ),
      ],
    );
  }

  // â”€â”€ Nutrition stats â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildNutritionStats() {
    final totalCals = _nutritionData.values
        .fold<double>(0, (s, n) => s + n.calories);
    final days = _nutritionData.values.where((n) => n.calories > 0).length;
    final avg = days > 0 ? totalCals / days : 0;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.analyticsBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total calories',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                          child: Text('ðŸ”¥',
                              style: TextStyle(fontSize: 14))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatBigNumber(totalCals.toInt()),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.analyticsPink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daily avg.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                          child: Text('ðŸ¥—',
                              style: TextStyle(fontSize: 14))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatBigNumber(avg.toInt()),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatBigNumber(int n) {
    if (n >= 1000) {
      final k = n ~/ 1000;
      final r = (n % 1000).toString().padLeft(3, '0');
      return '$k $r';
    }
    return n.toString();
  }

  // â”€â”€ Nutrition bar chart â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildNutritionChart() {
    if (_loading) {
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(color: AppColors.primary),
      ));
    }

    final sorted = _nutritionData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    if (sorted.every((e) => e.value.calories == 0)) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'No nutrition data for this period',
            style: TextStyle(color: AppColors.textLight),
          ),
        ),
      );
    }

    final maxCal = sorted
        .map((e) => e.value.calories)
        .reduce((a, b) => a > b ? a : b)
        .clamp(100, double.infinity);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(6),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Calories per day',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxCal * 1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.primary,
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      '${rod.toY.toInt()} kcal',
                      const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxCal / 3,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: Color(0xFFF0EDE6),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx >= sorted.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            DateFormat(_nutritionPeriod <= 7 ? 'E' : 'd')
                                .format(sorted[idx].key),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textLight,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: sorted.asMap().entries.map((e) {
                  final isToday = DateUtils.isSameDay(e.value.key, DateTime.now());
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value.calories,
                        gradient: LinearGradient(
                          colors: isToday
                              ? [AppColors.primary, AppColors.primaryLight]
                              : [
                                  AppColors.analyticsPink,
                                  const Color(0xFFFBCFE8)
                                ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: 20,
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
}

