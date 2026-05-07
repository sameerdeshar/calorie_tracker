import 'package:flutter/material.dart';
import '../theme.dart';

class NutritionMacroBar extends StatelessWidget {
  final String label;
  final double current;
  final double goal;
  final Color color;
  final String unit;

  const NutritionMacroBar({
    super.key,
    required this.label,
    required this.current,
    required this.goal,
    required this.color,
    this.unit = 'g',
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
    final overflow = current > goal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            Text(
              '${current.toStringAsFixed(1)}/${goal.toStringAsFixed(0)}$unit',
              style: TextStyle(
                fontSize: 12,
                color: overflow ? Colors.red : AppColors.textMed,
                fontWeight:
                    overflow ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(
              overflow ? Colors.red.shade400 : color,
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

