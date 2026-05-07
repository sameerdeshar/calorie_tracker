import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/food_entry.dart';
import '../theme.dart';

class FoodEntryTile extends StatelessWidget {
  final FoodEntry entry;
  final VoidCallback? onDelete;
  final bool showDate;

  const FoodEntryTile({
    super.key,
    required this.entry,
    this.onDelete,
    this.showDate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE4E4),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Color(0xFFEF4444), size: 22),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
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
            _buildThumbnail(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        showDate
                            ? DateFormat('MMM d').format(entry.timestamp)
                            : DateFormat('h:mm a').format(entry.timestamp),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _calorieBadge(),
                      const SizedBox(width: 8),
                      _macroChip('🥩', entry.nutrition.protein, 'P'),
                      const SizedBox(width: 4),
                      _macroChip('🌾', entry.nutrition.carbs, 'C'),
                      const SizedBox(width: 4),
                      _macroChip('🥑', entry.nutrition.fat, 'F'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (entry.imagePath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(entry.imagePath!),
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _emojiThumbnail(),
        ),
      );
    }
    return _emojiThumbnail();
  }

  Widget _emojiThumbnail() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          entry.mealType.emoji,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }

  Widget _calorieBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.calorieBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${entry.nutrition.calories.toInt()} kcal',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.calorieText,
        ),
      ),
    );
  }

  Widget _macroChip(String emoji, double value, String label) {
    return Text(
      '$emoji ${value.toStringAsFixed(0)}g',
      style: const TextStyle(
        fontSize: 11,
        color: AppColors.textMed,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
