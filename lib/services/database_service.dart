import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/food_entry.dart';
import '../models/nutrition.dart';
import '../models/weight_entry.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._();
  static DatabaseService get instance => _instance ??= DatabaseService._();

  Future<Database> get database async =>
      _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'health_app.db');
    return openDatabase(path, version: 2, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createFoodTable(db);
    await _createWeightTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createWeightTable(db);
    }
  }

  Future<void> _createFoodTable(Database db) async {
    await db.execute('''
      CREATE TABLE food_entries (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fat REAL NOT NULL,
        fiber REAL NOT NULL,
        sugar REAL NOT NULL,
        sodium REAL NOT NULL,
        cholesterol REAL NOT NULL,
        saturated_fat REAL NOT NULL,
        meal_type INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        serving_size REAL NOT NULL,
        serving_unit TEXT NOT NULL,
        image_path TEXT,
        notes TEXT
      )
    ''');
  }

  Future<void> _createWeightTable(Database db) async {
    await db.execute('''
      CREATE TABLE weight_entries (
        id TEXT PRIMARY KEY,
        weight_kg REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');
  }

  // â”€â”€ Food entries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> insertFoodEntry(FoodEntry entry) async {
    final db = await database;
    await db.insert('food_entries', _foodToMap(entry),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteFoodEntry(String id) async {
    final db = await database;
    await db.delete('food_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<FoodEntry>> getEntriesForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day).toIso8601String();
    final end =
        DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();
    final maps = await db.query('food_entries',
        where: 'timestamp >= ? AND timestamp <= ?',
        whereArgs: [start, end],
        orderBy: 'timestamp ASC');
    return maps.map(_mapToFood).toList();
  }

  Future<List<FoodEntry>> getAllEntries() async {
    final db = await database;
    final maps =
        await db.query('food_entries', orderBy: 'timestamp DESC');
    return maps.map(_mapToFood).toList();
  }

  Future<List<FoodEntry>> getRecentEntries(int limit) async {
    final db = await database;
    final maps = await db.query('food_entries',
        orderBy: 'timestamp DESC', limit: limit);
    return maps.map(_mapToFood).toList();
  }

  // â”€â”€ Weight entries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> insertWeightEntry(WeightEntry entry) async {
    final db = await database;
    await db.insert('weight_entries', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteWeightEntry(String id) async {
    final db = await database;
    await db.delete('weight_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<WeightEntry>> getWeightEntries({int? limit}) async {
    final db = await database;
    final maps = await db.query('weight_entries',
        orderBy: 'date DESC', limit: limit);
    return maps.map(WeightEntry.fromMap).toList();
  }

  Future<WeightEntry?> getLatestWeight() async {
    final entries = await getWeightEntries(limit: 1);
    return entries.isEmpty ? null : entries.first;
  }

  // â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Map<String, dynamic> _foodToMap(FoodEntry e) => {
        'id': e.id,
        'name': e.name,
        'calories': e.nutrition.calories,
        'protein': e.nutrition.protein,
        'carbs': e.nutrition.carbs,
        'fat': e.nutrition.fat,
        'fiber': e.nutrition.fiber,
        'sugar': e.nutrition.sugar,
        'sodium': e.nutrition.sodium,
        'cholesterol': e.nutrition.cholesterol,
        'saturated_fat': e.nutrition.saturatedFat,
        'meal_type': e.mealType.index,
        'timestamp': e.timestamp.toIso8601String(),
        'serving_size': e.servingSize,
        'serving_unit': e.servingUnit,
        'image_path': e.imagePath,
        'notes': e.notes,
      };

  FoodEntry _mapToFood(Map<String, dynamic> m) => FoodEntry(
        id: m['id'] as String,
        name: m['name'] as String,
        nutrition: Nutrition(
          calories: (m['calories'] as num).toDouble(),
          protein: (m['protein'] as num).toDouble(),
          carbs: (m['carbs'] as num).toDouble(),
          fat: (m['fat'] as num).toDouble(),
          fiber: (m['fiber'] as num).toDouble(),
          sugar: (m['sugar'] as num).toDouble(),
          sodium: (m['sodium'] as num).toDouble(),
          cholesterol: (m['cholesterol'] as num).toDouble(),
          saturatedFat: (m['saturated_fat'] as num).toDouble(),
        ),
        mealType: MealType.values[m['meal_type'] as int],
        timestamp: DateTime.parse(m['timestamp'] as String),
        servingSize: (m['serving_size'] as num).toDouble(),
        servingUnit: m['serving_unit'] as String,
        imagePath: m['image_path'] as String?,
        notes: m['notes'] as String?,
      );
}

