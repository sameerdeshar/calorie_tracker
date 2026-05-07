import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_entry.dart';
import '../providers/health_provider.dart';
import '../theme.dart';
import '../widgets/food_entry_tile.dart';
import 'log_food_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 0=today, 1=yesterday, -1=custom
  int _dateTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HealthProvider>().init();
    });
  }

  void _selectDateTab(int tab) {
    setState(() => _dateTab = tab);
    final provider = context.read<HealthProvider>();
    if (tab == 0) {
      provider.loadEntriesForDate(DateTime.now());
    } else if (tab == 1) {
      provider.loadEntriesForDate(
          DateTime.now().subtract(const Duration(days: 1)));
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: context.read<HealthProvider>().selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onSurface: AppColors.textDark,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null && mounted) {
      setState(() => _dateTab = -1);
      context.read<HealthProvider>().loadEntriesForDate(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<HealthProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          return SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(provider)),
                SliverToBoxAdapter(child: _buildDateTabs()),
                SliverToBoxAdapter(child: _buildCalorieCard(provider)),
                SliverToBoxAdapter(child: _buildMacroRow(provider)),
                SliverToBoxAdapter(child: _buildWaterRow(provider)),
                SliverToBoxAdapter(child: _buildMealsHeader()),
                _buildMealsList(provider),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
    );
  }

  // â”€â”€ Header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildHeader(HealthProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${provider.profile.name}! ðŸ‘‹',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMed,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Let's start your\nhealthy day",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          _buildAvatar(provider.profile.name),
        ],
      ),
    );
  }

  Widget _buildAvatar(String name) {
    return Container(
      width: 46,
      height: 46,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  // â”€â”€ Date tabs â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildDateTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _dateChip('Today', 0),
          const SizedBox(width: 8),
          _dateChip('Yesterday', 1),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _dateTab == -1
                    ? AppColors.primary
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000).withAlpha(8),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color:
                    _dateTab == -1 ? Colors.white : AppColors.textMed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateChip(String label, int index) {
    final selected = _dateTab == index;
    return GestureDetector(
      onTap: () => _selectDateTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.textDark : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (!selected)
              BoxShadow(
                color: const Color(0xFF000000).withAlpha(8),
                blurRadius: 6,
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textMed,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // â”€â”€ Calorie card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildCalorieCard(HealthProvider provider) {
    final remaining = provider.caloriesRemaining;
    final consumed = provider.caloriesConsumed;
    final goal = provider.profile.dailyCalorieGoal;
    final isOver = consumed > goal;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isOver
              ? const Color(0xFFFFE4E4)
              : AppColors.calorieBg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOver
                        ? consumed.toInt().toString()
                        : remaining.toInt().toString(),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: isOver
                          ? const Color(0xFFDC2626)
                          : AppColors.calorieText,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOver ? 'Calories over goal' : 'Calories left',
                    style: TextStyle(
                      fontSize: 14,
                      color: isOver
                          ? const Color(0xFFDC2626)
                          : AppColors.calorieText.withAlpha(180),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _calorieStatPill(
                          'ðŸ”¥ ${consumed.toInt()} eaten',
                          isOver
                              ? const Color(0xFFDC2626)
                              : AppColors.calorieText),
                      const SizedBox(width: 8),
                      _calorieStatPill(
                          'ðŸŽ¯ ${goal.toInt()} goal',
                          isOver
                              ? const Color(0xFFDC2626)
                              : AppColors.calorieText),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  isOver ? 'âš ï¸' : 'ðŸ”¥',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _calorieStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(120),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // â”€â”€ Macro row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildMacroRow(HealthProvider provider) {
    final n = provider.todayNutrition;
    final p = provider.profile;
    final proteinDiff = n.protein - p.dailyProteinGoal;
    final carbsDiff = p.dailyCarbGoal - n.carbs;
    final fatDiff = p.dailyFatGoal - n.fat;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          _macroCard(
            emoji: 'ðŸ—',
            label: proteinDiff >= 0 ? 'Protein left' : 'Protein over',
            value:
                '${proteinDiff.abs().toStringAsFixed(0)}g',
            bgColor: AppColors.proteinBg,
            valueColor: AppColors.proteinColor,
          ),
          const SizedBox(width: 10),
          _macroCard(
            emoji: 'ðŸŒ¾',
            label: carbsDiff >= 0 ? 'Carbs left' : 'Carbs over',
            value: '${carbsDiff.abs().toStringAsFixed(0)}g',
            bgColor: AppColors.carbsBg,
            valueColor: AppColors.carbsColor,
          ),
          const SizedBox(width: 10),
          _macroCard(
            emoji: 'ðŸ¥‘',
            label: fatDiff >= 0 ? 'Fats left' : 'Fats over',
            value: '${fatDiff.abs().toStringAsFixed(0)}g',
            bgColor: AppColors.fatBg,
            valueColor: AppColors.fatColor,
          ),
        ],
      ),
    );
  }

  Widget _macroCard({
    required String emoji,
    required String label,
    required String value,
    required Color bgColor,
    required Color valueColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withAlpha(6),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textLight,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // â”€â”€ Water row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildWaterRow(HealthProvider provider) {
    const goal = 8;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withAlpha(6),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('ðŸ’§', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Water',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textDark),
                ),
                Text(
                  '${provider.waterGlasses}/$goal glasses',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textLight),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: List.generate(
                  goal,
                  (i) => Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final newVal = i < provider.waterGlasses
                            ? i
                            : provider.waterGlasses + 1;
                        provider.setWater(newVal.clamp(0, goal));
                      },
                      child: Container(
                        height: 28,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i < provider.waterGlasses
                              ? const Color(0xFF60A5FA)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            'ðŸ’§',
                            style: TextStyle(
                              fontSize: i < provider.waterGlasses ? 12 : 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // â”€â”€ Meals list â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildMealsHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Recently uploaded',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          TextButton(
            onPressed: () => _openAddFood(MealType.snack),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
            ),
            child: const Text(
              '+ Add food',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  SliverList _buildMealsList(HealthProvider provider) {
    final entries = [...provider.todayEntries]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (entries.isEmpty) {
      return SliverList(
        delegate: SliverChildListDelegate([
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('ðŸ½ï¸', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 12),
                  const Text(
                    'No food logged yet',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap the + button to log your first meal',
                    style: TextStyle(
                        color: AppColors.textLight, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _openAddFood(MealType.breakfast),
                    icon: const Icon(Icons.add),
                    label: const Text('Log Breakfast'),
                  ),
                ],
              ),
            ),
          ),
        ]),
      );
    }

    // Group by meal type
    final grouped = <MealType, List<FoodEntry>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.mealType, () => []).add(entry);
    }

    final sections = <Widget>[];
    for (final mealType in MealType.values) {
      final mealEntries = grouped[mealType];
      if (mealEntries == null || mealEntries.isEmpty) continue;

      sections.add(_mealGroupHeader(mealType, mealEntries));
      for (final entry in mealEntries) {
        sections.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: FoodEntryTile(
              entry: entry,
              onDelete: () =>
                  provider.removeFoodEntry(entry.id),
            ),
          ),
        );
      }
    }

    return SliverList(
      delegate: SliverChildListDelegate(sections),
    );
  }

  Widget _mealGroupHeader(MealType type, List<FoodEntry> entries) {
    final totalCal =
        entries.fold<double>(0, (s, e) => s + e.nutrition.calories);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: Row(
        children: [
          Text(type.emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            type.label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.calorieBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${totalCal.toInt()} kcal',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.calorieText,
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _openAddFood(type),
            child: const Icon(Icons.add_circle_outline,
                size: 18, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  void _openAddFood(MealType mealType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LogFoodScreen(initialMealType: mealType),
      ),
    );
  }
}

