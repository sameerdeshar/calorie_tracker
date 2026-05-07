class WeightEntry {
  final String id;
  final double weightKg;
  final DateTime date;
  final String? note;

  WeightEntry({
    required this.id,
    required this.weightKg,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'weight_kg': weightKg,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory WeightEntry.fromMap(Map<String, dynamic> map) => WeightEntry(
        id: map['id'] as String,
        weightKg: (map['weight_kg'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String?,
      );
}

