import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nutrition.dart';

class GeminiAnalysisResult {
  final String foodName;
  final Nutrition nutrition;
  final double servingSize;
  final String servingUnit;
  final String description;
  final List<String> ingredients;

  GeminiAnalysisResult({
    required this.foodName,
    required this.nutrition,
    required this.servingSize,
    required this.servingUnit,
    required this.description,
    required this.ingredients,
  });
}

class ApiKeyMissingException implements Exception {
  final String message =
      'No Gemini API key found. Please add your free API key in Settings → AI Setup.';
}

class GeminiService {
  static const String _prefKey = 'gemini_api_key';
  static const String _defaultUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent';

  Future<String> _resolveApiKey() async {
    // 1. User's own key (stored in prefs) takes priority
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefKey);
    if (stored != null && stored.isNotEmpty) return stored;

    // 2. Fall back to .env (developer key / pre-configured)
    final envKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (envKey.isNotEmpty) return envKey;

    throw ApiKeyMissingException();
  }

  String get _baseUrl =>
      dotenv.env['GEMINI_BASE_URL'] ?? _defaultUrl;

  static const String _nutritionPrompt = '''
Analyze this food item and provide detailed nutritional information in JSON format.
Respond ONLY with a valid JSON object, no markdown, no explanation.

JSON format:
{
  "foodName": "name of the food",
  "description": "brief description",
  "servingSize": 100,
  "servingUnit": "grams",
  "ingredients": ["ingredient1", "ingredient2"],
  "nutrition": {
    "calories": 0,
    "protein": 0,
    "carbs": 0,
    "fat": 0,
    "fiber": 0,
    "sugar": 0,
    "sodium": 0,
    "cholesterol": 0,
    "saturatedFat": 0
  }
}

All nutritional values should be numbers in grams (except calories in kcal, sodium in mg, cholesterol in mg).
Be as accurate as possible with typical nutritional values for this food.
''';

  Future<GeminiAnalysisResult> analyzeImage(File imageFile) async {
    final apiKey = await _resolveApiKey();
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);
    final ext = imageFile.path.split('.').last.toLowerCase();
    final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': 'Analyze the food in this image. $_nutritionPrompt'},
            {
              'inlineData': {'mimeType': mimeType, 'data': base64Image}
            }
          ]
        }
      ],
      'generationConfig': {'temperature': 0.1, 'maxOutputTokens': 1024}
    });

    return _callApi(body, apiKey);
  }

  Future<GeminiAnalysisResult> analyzeText(String foodDescription) async {
    final apiKey = await _resolveApiKey();
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': 'Food item: "$foodDescription"\n$_nutritionPrompt'}
          ]
        }
      ],
      'generationConfig': {'temperature': 0.1, 'maxOutputTokens': 1024}
    });

    return _callApi(body, apiKey);
  }

  /// Validates an API key by making a minimal test request.
  Future<bool> testApiKey(String key) async {
    try {
      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': 'Say "ok"'}
            ]
          }
        ],
        'generationConfig': {'maxOutputTokens': 5}
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl?key=${key.trim()}'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<GeminiAnalysisResult> _callApi(String body, String apiKey) async {
    final response = await http.post(
      Uri.parse('$_baseUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Gemini API error ${response.statusCode}: ${_extractError(response.body)}');
    }

    final data = jsonDecode(response.body);
    final text =
        data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
    return _parseResponse(text);
  }

  String _extractError(String body) {
    try {
      final json = jsonDecode(body);
      return json['error']?['message'] ?? body;
    } catch (_) {
      return body;
    }
  }

  GeminiAnalysisResult _parseResponse(String text) {
    try {
      final clean = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final start = clean.indexOf('{');
      final end = clean.lastIndexOf('}');
      if (start == -1 || end == -1) throw FormatException('No JSON in response');

      final json = jsonDecode(clean.substring(start, end + 1)) as Map<String, dynamic>;
      final n = json['nutrition'] as Map<String, dynamic>? ?? {};

      return GeminiAnalysisResult(
        foodName: json['foodName']?.toString() ?? 'Unknown Food',
        description: json['description']?.toString() ?? '',
        servingSize: (json['servingSize'] ?? 100).toDouble(),
        servingUnit: json['servingUnit']?.toString() ?? 'grams',
        ingredients: (json['ingredients'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        nutrition: Nutrition(
          calories: (n['calories'] ?? 0).toDouble(),
          protein: (n['protein'] ?? 0).toDouble(),
          carbs: (n['carbs'] ?? 0).toDouble(),
          fat: (n['fat'] ?? 0).toDouble(),
          fiber: (n['fiber'] ?? 0).toDouble(),
          sugar: (n['sugar'] ?? 0).toDouble(),
          sodium: (n['sodium'] ?? 0).toDouble(),
          cholesterol: (n['cholesterol'] ?? 0).toDouble(),
          saturatedFat: (n['saturatedFat'] ?? 0).toDouble(),
        ),
      );
    } catch (e) {
      throw Exception('Failed to parse response: $e');
    }
  }
}
