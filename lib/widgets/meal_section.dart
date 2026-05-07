import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../theme.dart';
import 'food_entry_tile.dart';

class MealSection extends StatelessWidget {
  final MealType mealType;
  final List<FoodEntry> entries;
  final VoidCallback onAddTap;
  final void Function(String id) onDeleteEntry;
  final Color accentColor;

  const MealSection({
    super.key,
    required this.mealType,
    required this.entries,
    required this.onAddTap,
    required this.onDeleteEntry,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final totalCalories =
        entries.fold<double>(0, (s, e) => s + e.nutrition.calories);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    mealType.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealType.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      if (totalCalories > 0)
                        Text(
                          '${totalCalories.toInt()} kcal',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMed,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onAddTap,
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.add, color: accentColor, size: 18),
                  ),
                ),
              ],
            ),
          ),
          if (entries.isNotEmpty) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                children: entries
                    .map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: FoodEntryTile(
                            entry: e,
                            onDelete: () => onDeleteEntry(e.id),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

