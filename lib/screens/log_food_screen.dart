import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/food_entry.dart';
import '../models/nutrition.dart';
import '../providers/health_provider.dart';
import '../services/gemini_service.dart';
import '../theme.dart';
import 'api_key_screen.dart';

enum _Mode { pick, photo, text, manual }

class LogFoodScreen extends StatefulWidget {
  final MealType initialMealType;
  const LogFoodScreen({super.key, required this.initialMealType});

  @override
  State<LogFoodScreen> createState() => _LogFoodScreenState();
}

class _LogFoodScreenState extends State<LogFoodScreen> {
  late MealType _mealType;
  _Mode _mode = _Mode.pick;

  final _gemini = GeminiService();
  GeminiAnalysisResult? _result;
  bool _analyzing = false;
  String? _error;
  File? _image;

  final _textCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _fiberCtrl = TextEditingController();
  final _servCtrl = TextEditingController(text: '1');
  final _servUnitCtrl = TextEditingController(text: 'serving');

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    for (final c in [
      _textCtrl, _nameCtrl, _calCtrl, _proteinCtrl,
      _carbsCtrl, _fatCtrl, _fiberCtrl, _servCtrl, _servUnitCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetToPickMode() {
    setState(() {
      _mode = _Mode.pick;
      _result = null;
      _error = null;
      _analyzing = false;
      _image = null;
      _textCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed:
              _mode == _Mode.pick ? () => Navigator.pop(context) : _resetToPickMode,
        ),
      ),
      body: Column(
        children: [
          _buildMealPicker(),
          Expanded(
            child: switch (_mode) {
              _Mode.pick   => _buildPicker(),
              _Mode.photo  => _buildPhotoMode(),
              _Mode.text   => _buildTextMode(),
              _Mode.manual => _buildManualMode(),
            },
          ),
        ],
      ),
    );
  }

  String get _title => switch (_mode) {
        _Mode.pick   => 'Log Food',
        _Mode.photo  => 'Photo Analysis',
        _Mode.text   => 'Describe Food',
        _Mode.manual => 'Manual Entry',
      };

  // ── Meal picker ───────────────────────────────────────────────────────────

  Widget _buildMealPicker() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: MealType.values.map((type) {
            final sel = _mealType == type;
            return GestureDetector(
              onTap: () => setState(() => _mealType = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? AppColors.textDark : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(type.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 5),
                    Text(
                      type.label,
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.textMed,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Mode picker ───────────────────────────────────────────────────────────

  Widget _buildPicker() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'How do you want to log?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 24),
        _modeCard(
          emoji: '📷',
          title: 'Photo Analysis',
          subtitle: 'Take or upload a photo — AI does the rest',
          badge: 'AI',
          badgeBg: AppColors.calorieBg,
          badgeColor: AppColors.calorieText,
          onTap: () => _enterAiMode(_Mode.photo),
        ),
        const SizedBox(height: 12),
        _modeCard(
          emoji: '✍️',
          title: 'Describe Food',
          subtitle: 'Type what you ate, AI estimates nutrition',
          badge: 'AI',
          badgeBg: AppColors.calorieBg,
          badgeColor: AppColors.calorieText,
          onTap: () => _enterAiMode(_Mode.text),
        ),
        const SizedBox(height: 12),
        _modeCard(
          emoji: '📝',
          title: 'Manual Entry',
          subtitle: 'Enter calories and macros yourself',
          onTap: () => setState(() => _mode = _Mode.manual),
        ),
        const SizedBox(height: 24),
        _buildApiKeyBanner(),
      ],
    );
  }

  Widget _modeCard({
    required String emoji,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
    Color badgeBg = AppColors.surfaceVariant,
    Color badgeColor = AppColors.textMed,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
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
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.textDark,
                        )),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(badge,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: badgeColor)),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMed)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }

  Widget _buildApiKeyBanner() {
    return FutureBuilder<String?>(
      future: _getStoredKey(),
      builder: (context, snap) {
        // Key exists — don't show banner
        if (snap.hasData && snap.data != null && snap.data!.isNotEmpty) {
          return const SizedBox.shrink();
        }
        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
            );
            setState(() {}); // refresh banner
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.fatBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.fatColor.withAlpha(80)),
            ),
            child: const Row(
              children: [
                Text('🔑', style: TextStyle(fontSize: 20)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Add your free Gemini API key to unlock AI features',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 12, color: AppColors.textMed),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String?> _getStoredKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('gemini_api_key');
  }

  Future<void> _enterAiMode(_Mode mode) async {
    final key = await _getStoredKey();
    if ((key == null || key.isEmpty) && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
      );
      // Check again
      final keyAfter = await _getStoredKey();
      if ((keyAfter == null || keyAfter.isEmpty)) return;
    }
    if (mounted) {
      setState(() => _mode = mode);
      if (mode == _Mode.photo) _showImageSourcePicker();
    }
  }

  // ── Photo mode ────────────────────────────────────────────────────────────

  Widget _buildPhotoMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (!_analyzing && _result == null) ...[
            _buildImageArea(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _actionBtn(
                    Icons.camera_alt_rounded, 'Camera',
                    () => _pickImage(ImageSource.camera))),
                const SizedBox(width: 12),
                Expanded(child: _actionBtn(
                    Icons.photo_library_rounded, 'Gallery',
                    () => _pickImage(ImageSource.gallery))),
              ],
            ),
          ],
          if (_analyzing) _loadingCard('Analyzing photo with AI...'),
          if (_error != null) _errorCard(_error!),
          if (_result != null) _resultCard(),
        ],
      ),
    );
  }

  Widget _buildImageArea() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: _image != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Stack(fit: StackFit.expand, children: [
                Image.file(_image!, fit: BoxFit.cover),
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: () =>
                        setState(() { _image = null; _result = null; _error = null; }),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                          color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ]),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                      color: AppColors.calorieBg, shape: BoxShape.circle),
                  child: const Text('📷', style: TextStyle(fontSize: 32)),
                ),
                const SizedBox(height: 12),
                const Text('Take or choose a food photo',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark)),
              ],
            ),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.textDark)),
          ],
        ),
      ),
    );
  }

  // ── Text mode ─────────────────────────────────────────────────────────────

  Widget _buildTextMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What did you eat?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 6),
          const Text('Be specific for better results',
              style: TextStyle(fontSize: 13, color: AppColors.textMed)),
          const SizedBox(height: 16),
          TextField(
            controller: _textCtrl,
            maxLines: 4,
            autofocus: true,
            decoration: const InputDecoration(
              hintText:
                  'e.g. "2 scrambled eggs with toast"\nor "Large Big Mac meal from McDonald\'s"',
            ),
          ),
          const SizedBox(height: 16),
          if (!_analyzing && _result == null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _analyzeText,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Analyze with AI'),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
          if (_analyzing) _loadingCard('Estimating nutrition...'),
          if (_error != null) _errorCard(_error!),
          if (_result != null) _resultCard(),
        ],
      ),
    );
  }

  // ── Manual mode ───────────────────────────────────────────────────────────

  Widget _buildManualMode() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Add food manually',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark)),
        const SizedBox(height: 20),
        _field(_nameCtrl, 'Food name *', Icons.restaurant_rounded),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _field(_servCtrl, 'Serving', null, kb: TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(child: _field(_servUnitCtrl, 'Unit', null)),
        ]),
        const SizedBox(height: 20),
        const Text('NUTRITION',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                color: AppColors.textLight, letterSpacing: 1.2)),
        const SizedBox(height: 10),
        _field(_calCtrl, 'Calories (kcal) *',
            Icons.local_fire_department_rounded, kb: TextInputType.number),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _field(_proteinCtrl, 'Protein (g)',
              Icons.fitness_center_rounded, kb: TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(child: _field(_carbsCtrl, 'Carbs (g)',
              Icons.grain_rounded, kb: TextInputType.number)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _field(_fatCtrl, 'Fat (g)',
              Icons.opacity_rounded, kb: TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(child: _field(_fiberCtrl, 'Fiber (g)',
              Icons.eco_rounded, kb: TextInputType.number)),
        ]),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _saveManual,
            icon: const Icon(Icons.add_circle_rounded),
            label: const Text('Add to Log'),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData? icon,
      {TextInputType kb = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: kb,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null
            ? Icon(icon, color: AppColors.primary, size: 20)
            : null,
      ),
    );
  }

  // ── Shared widgets ────────────────────────────────────────────────────────

  Widget _loadingCard(String msg) {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
          color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(msg, style: const TextStyle(color: AppColors.textMed, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _errorCard(String msg) {
    final isKeyError = msg.contains('API key') || msg.contains('No Gemini');
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.error_outline_rounded,
                color: Color(0xFFEF4444), size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Analysis failed',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFDC2626))),
            ),
            GestureDetector(
              onTap: () => setState(() => _error = null),
              child: const Icon(Icons.close, size: 16, color: Color(0xFFDC2626)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(msg, style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B))),
          if (isKeyError) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
                );
                setState(() => _error = null);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Set Up API Key →',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultCard() {
    final r = _result!;
    return Container(
      margin: const EdgeInsets.only(top: 16),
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
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.calorieBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(children: [
              const Text('✅', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.foodName,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.calorieText)),
                  if (r.description.isNotEmpty)
                    Text(r.description,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.calorieText.withAlpha(180))),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Big calorie display
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      r.nutrition.calories.toInt().toString(),
                      style: const TextStyle(
                          fontSize: 44, fontWeight: FontWeight.w900,
                          color: AppColors.calorieText, height: 1),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6, left: 4),
                      child: Text('kcal',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textMed, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Macro chips
                Row(children: [
                  _macroChip('🥩', 'Protein', r.nutrition.protein,
                      AppColors.proteinBg, AppColors.proteinColor),
                  const SizedBox(width: 8),
                  _macroChip('🌾', 'Carbs', r.nutrition.carbs,
                      AppColors.carbsBg, AppColors.carbsColor),
                  const SizedBox(width: 8),
                  _macroChip('🥑', 'Fat', r.nutrition.fat,
                      AppColors.fatBg, AppColors.fatColor),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  _miniInfo('Fiber', '${r.nutrition.fiber.toStringAsFixed(1)}g'),
                  _miniInfo('Sugar', '${r.nutrition.sugar.toStringAsFixed(1)}g'),
                  _miniInfo('Sodium', '${r.nutrition.sodium.toInt()}mg'),
                  _miniInfo('Serving', '${r.servingSize.toInt()} ${r.servingUnit}'),
                ]),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveResult,
                    icon: const Icon(Icons.add_circle_rounded, size: 20),
                    label: Text('Add to ${_mealType.label}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroChip(String emoji, String label, double value, Color bg, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text('${value.toStringAsFixed(1)}g',
              style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 14)),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMed)),
        ]),
      ),
    );
  }

  Widget _miniInfo(String label, String value) {
    return Expanded(
      child: Column(children: [
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.textDark)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
      ]),
    );
  }

  // ── Image source picker ───────────────────────────────────────────────────

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              _srcOption('📷', 'Take Photo', 'Use your camera', () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              }),
              const SizedBox(height: 10),
              _srcOption('🖼️', 'Choose from Gallery', 'Pick from your photos', () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _srcOption(String emoji, String title, String sub, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.textDark)),
            Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.textMed)),
          ]),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textLight),
        ]),
      ),
    );
  }

  // ── Handlers ──────────────────────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final picked = await ImagePicker()
        .pickImage(source: source, maxWidth: 1024, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _result = null;
      _error = null;
      _analyzing = true;
    });

    try {
      final r = await _gemini.analyzeImage(_image!);
      setState(() { _result = r; _analyzing = false; });
    } on ApiKeyMissingException catch (e) {
      setState(() { _error = e.message; _analyzing = false; });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _analyzing = false;
      });
    }
  }

  Future<void> _analyzeText() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() { _analyzing = true; _error = null; _result = null; });

    try {
      final r = await _gemini.analyzeText(text);
      setState(() { _result = r; _analyzing = false; });
    } on ApiKeyMissingException catch (e) {
      setState(() { _error = e.message; _analyzing = false; });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _analyzing = false;
      });
    }
  }

  void _saveResult() {
    final r = _result!;
    context.read<HealthProvider>().addFoodEntry(FoodEntry(
      id: const Uuid().v4(),
      name: r.foodName,
      nutrition: r.nutrition,
      mealType: _mealType,
      timestamp: DateTime.now(),
      servingSize: r.servingSize,
      servingUnit: r.servingUnit,
      imagePath: _image?.path,
    ));
    Navigator.pop(context);
    _snack('${r.foodName} added to ${_mealType.label}');
  }

  void _saveManual() {
    final name = _nameCtrl.text.trim();
    final cals = double.tryParse(_calCtrl.text) ?? 0;
    if (name.isEmpty || cals == 0) {
      _snack('Enter food name and calories', isError: true);
      return;
    }
    context.read<HealthProvider>().addFoodEntry(FoodEntry(
      id: const Uuid().v4(),
      name: name,
      nutrition: Nutrition(
        calories: cals,
        protein: double.tryParse(_proteinCtrl.text) ?? 0,
        carbs: double.tryParse(_carbsCtrl.text) ?? 0,
        fat: double.tryParse(_fatCtrl.text) ?? 0,
        fiber: double.tryParse(_fiberCtrl.text) ?? 0,
      ),
      mealType: _mealType,
      timestamp: DateTime.now(),
      servingSize: double.tryParse(_servCtrl.text) ?? 1,
      servingUnit: _servUnitCtrl.text.isEmpty ? 'serving' : _servUnitCtrl.text,
    ));
    Navigator.pop(context);
    _snack('$name added to ${_mealType.label}');
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.bmiObese : AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}
