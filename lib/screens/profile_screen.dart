import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../providers/health_provider.dart';
import '../theme.dart';
import '../utils/unit_converter.dart';
import 'api_key_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _heightFtCtrl;
  late TextEditingController _heightInCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _goalWeightCtrl;
  late TextEditingController _customCalCtrl;
  late ActivityLevel _activity;
  late Goal _goal;
  late bool _isMale;
  bool _useCustomCal = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<HealthProvider>().profile;
    final isMetric = context.read<HealthProvider>().isMetric;
    _nameCtrl = TextEditingController(text: p.name);
    _ageCtrl = TextEditingController(text: p.age.toString());
    _customCalCtrl = TextEditingController(
        text: p.customCalorieGoal?.toStringAsFixed(0) ?? '');
    _activity = p.activityLevel;
    _goal = p.goal;
    _isMale = p.isMale;
    _useCustomCal = p.customCalorieGoal != null;
    _initHeightWeight(p, isMetric);

    final gw = context.read<HealthProvider>().goalWeightKg;
    _goalWeightCtrl = TextEditingController(
      text: gw != null
          ? (isMetric ? gw.toStringAsFixed(1) : UnitConverter.kgToLbs(gw).toStringAsFixed(1))
          : '',
    );
  }

  void _initHeightWeight(UserProfile p, bool isMetric) {
    if (isMetric) {
      _heightCtrl = TextEditingController(text: p.heightCm.toStringAsFixed(0));
      _heightFtCtrl = TextEditingController();
      _heightInCtrl = TextEditingController();
      _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(1));
    } else {
      _heightCtrl = TextEditingController();
      final fi = UnitConverter.cmToFeetInches(p.heightCm);
      _heightFtCtrl = TextEditingController(text: fi.feet.toString());
      _heightInCtrl =
          TextEditingController(text: fi.inches.toStringAsFixed(0));
      _weightCtrl = TextEditingController(
          text: UnitConverter.kgToLbs(p.weightKg).toStringAsFixed(1));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _heightFtCtrl.dispose();
    _heightInCtrl.dispose();
    _weightCtrl.dispose();
    _goalWeightCtrl.dispose();
    _customCalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<HealthProvider>(
        builder: (context, provider, _) {
          return SafeArea(
            child: Form(
              key: _formKey,
              onChanged: () => setState(() => _hasChanges = true),
              child: ListView(
                padding:
                    const EdgeInsets.fromLTRB(20, 20, 20, 100),
                children: [
                  _buildHeader(provider),
                  const SizedBox(height: 20),
                  _buildApiKeyCard(),
                  const SizedBox(height: 20),
                  _buildUnitToggle(provider),
                  const SizedBox(height: 20),
                  _buildSection('Personal Info', [
                    _textField(_nameCtrl, 'Full Name',
                        Icons.person_outline_rounded),
                    const SizedBox(height: 12),
                    _genderSelector(),
                    const SizedBox(height: 12),
                    _textField(_ageCtrl, 'Age', Icons.cake_outlined,
                        keyboard: TextInputType.number),
                    const SizedBox(height: 12),
                    _buildHeightInput(provider.isMetric),
                    const SizedBox(height: 12),
                    _buildWeightInput(provider.isMetric),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Goal Weight', [
                    _textField(
                      _goalWeightCtrl,
                      'Goal weight (${provider.weightUnit})',
                      Icons.flag_outlined,
                      keyboard: TextInputType.number,
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Activity Level', [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ActivityLevel.values.map((level) {
                        final sel = _activity == level;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _activity = level),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              level.label,
                              style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : AppColors.textMed,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Your Goal', [
                    ...Goal.values.map((g) {
                      final goalEmojis = ['ðŸƒ', 'âš–ï¸', 'ðŸ“ˆ', 'ðŸ’ª'];
                      final sel = _goal == g;
                      return GestureDetector(
                        onTap: () => setState(() => _goal = g),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary.withAlpha(12)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(14),
                            border: sel
                                ? Border.all(
                                    color: AppColors.primary,
                                    width: 1.5)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Text(goalEmojis[g.index],
                                  style:
                                      const TextStyle(fontSize: 20)),
                              const SizedBox(width: 12),
                              Text(
                                g.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: sel
                                      ? AppColors.primary
                                      : AppColors.textDark,
                                ),
                              ),
                              const Spacer(),
                              if (sel)
                                const Icon(Icons.check_circle_rounded,
                                    color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),
                  ]),
                  const SizedBox(height: 20),
                  _buildSection('Calorie Goal', [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Custom calorie goal',
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDark),
                        ),
                        Switch(
                          value: _useCustomCal,
                          onChanged: (v) =>
                              setState(() => _useCustomCal = v),
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                    if (_useCustomCal) ...[
                      const SizedBox(height: 10),
                      _textField(_customCalCtrl, 'Daily Calories (kcal)',
                          Icons.local_fire_department_outlined,
                          keyboard: TextInputType.number),
                    ],
                    if (!_useCustomCal)
                      _infoChip(
                          'Auto-calculated based on your stats & goal'),
                  ]),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: _hasChanges ? () => _save(provider) : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor:
                          _hasChanges ? AppColors.primary : AppColors.border,
                    ),
                    child: const Text('Save Profile',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── AI / API key ──────────────────────────────────────────────────────────

  Widget _buildApiKeyCard() {
    return FutureBuilder<String?>(
      future: _getStoredKey(),
      builder: (context, snap) {
        final hasKey = snap.hasData && snap.data != null && snap.data!.isNotEmpty;
        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
            );
            setState(() {}); // refresh
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: hasKey ? AppColors.fiberBg : AppColors.fatBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: hasKey
                    ? AppColors.fiberColor.withAlpha(80)
                    : AppColors.fatColor.withAlpha(80),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: hasKey ? AppColors.fiberColor : AppColors.fatColor,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    hasKey ? '🤖' : '🔑',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasKey ? 'AI Features Active' : 'Set Up AI Features',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: hasKey
                              ? AppColors.fiberColor
                              : AppColors.fatColor,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        hasKey
                            ? 'Gemini API key is configured'
                            : 'Add your free Gemini API key',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMed),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: hasKey ? AppColors.fiberColor : AppColors.fatColor,
                ),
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

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(HealthProvider provider) {
    final bmi = provider.bmi;
    final bmiColor = _bmiColor(bmi);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    provider.profile.name.isNotEmpty
                        ? provider.profile.name[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.profile.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      provider.profile.goal.label,
                      style: TextStyle(
                          color: Colors.white.withAlpha(180),
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'BMI ${bmi.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: bmiColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _headerStat(
                    'BMR', '${provider.profile.bmr.toInt()} kcal'),
                _divider(),
                _headerStat(
                    'TDEE', '${provider.profile.tdee.toInt()} kcal'),
                _divider(),
                _headerStat('Goal',
                    '${provider.profile.dailyCalorieGoal.toInt()} kcal'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withAlpha(180),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 30,
        color: Colors.white.withAlpha(60),
      );

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return AppColors.bmiUnderweight;
    if (bmi < 25) return AppColors.bmiNormal;
    if (bmi < 30) return AppColors.bmiOverweight;
    return AppColors.bmiObese;
  }

  // â”€â”€ Unit toggle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildUnitToggle(HealthProvider provider) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _unitOption('ðŸŒ  Metric (kg, cm)', provider.isMetric, () {
            if (!provider.isMetric) {
              _switchUnits(true, provider);
            }
          }),
          _unitOption('ðŸ‡ºðŸ‡¸  Imperial (lbs, ft)', !provider.isMetric, () {
            if (provider.isMetric) {
              _switchUnits(false, provider);
            }
          }),
        ],
      ),
    );
  }

  Widget _unitOption(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF000000).withAlpha(10),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
              color:
                  selected ? AppColors.textDark : AppColors.textMed,
            ),
          ),
        ),
      ),
    );
  }

  void _switchUnits(bool toMetric, HealthProvider provider) {
    final p = provider.profile;
    setState(() {
      if (toMetric) {
        // Convert imperial inputs to metric
        final ft = int.tryParse(_heightFtCtrl.text) ?? 0;
        final inches = double.tryParse(_heightInCtrl.text) ?? 0;
        final cm = UnitConverter.feetInchesToCm(ft, inches);
        _heightCtrl.text = cm.toStringAsFixed(0);
        final lbs = double.tryParse(_weightCtrl.text) ?? 0;
        _weightCtrl.text = UnitConverter.lbsToKg(lbs).toStringAsFixed(1);
      } else {
        // Convert metric inputs to imperial
        final cm = double.tryParse(_heightCtrl.text) ?? p.heightCm;
        final fi = UnitConverter.cmToFeetInches(cm);
        _heightFtCtrl.text = fi.feet.toString();
        _heightInCtrl.text = fi.inches.toStringAsFixed(0);
        final kg = double.tryParse(_weightCtrl.text) ?? p.weightKg;
        _weightCtrl.text = UnitConverter.kgToLbs(kg).toStringAsFixed(1);
      }
      if (_goalWeightCtrl.text.isNotEmpty) {
        final val = double.tryParse(_goalWeightCtrl.text) ?? 0;
        if (toMetric && val > 0) {
          _goalWeightCtrl.text = UnitConverter.lbsToKg(val).toStringAsFixed(1);
        } else if (!toMetric && val > 0) {
          _goalWeightCtrl.text = UnitConverter.kgToLbs(val).toStringAsFixed(1);
        }
      }
    });
    provider.setUnitSystem(toMetric);
  }

  // â”€â”€ Form helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }

  Widget _buildHeightInput(bool isMetric) {
    if (isMetric) {
      return _textField(_heightCtrl, 'Height (cm)', Icons.height_rounded,
          keyboard: TextInputType.number);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Height',
            style: TextStyle(
                fontSize: 13,
                color: AppColors.textMed,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _heightFtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Feet',
                  prefixIcon: Icon(Icons.height_rounded,
                      color: AppColors.primary, size: 20),
                  suffixText: 'ft',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _heightInCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Inches',
                  suffixText: 'in',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeightInput(bool isMetric) {
    return TextFormField(
      controller: _weightCtrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: isMetric ? 'Weight (kg)' : 'Weight (lbs)',
        prefixIcon: const Icon(Icons.monitor_weight_outlined,
            color: AppColors.primary, size: 20),
        suffixText: isMetric ? 'kg' : 'lbs',
      ),
    );
  }

  Widget _genderSelector() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _genderOption('â™‚  Male', true),
          _genderOption('â™€  Female', false),
        ],
      ),
    );
  }

  Widget _genderOption(String label, bool isMale) {
    final sel = _isMale == isMale;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isMale = isMale),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: sel ? Colors.white : AppColors.textMed,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  // â”€â”€ Save â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> _save(HealthProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final isMetric = provider.isMetric;

    double heightCm;
    if (isMetric) {
      heightCm = double.tryParse(_heightCtrl.text) ?? 170;
    } else {
      final ft = int.tryParse(_heightFtCtrl.text) ?? 5;
      final inches = double.tryParse(_heightInCtrl.text) ?? 7;
      heightCm = UnitConverter.feetInchesToCm(ft, inches);
    }

    final weightInput = double.tryParse(_weightCtrl.text) ?? 70;
    final weightKg = provider.toKg(weightInput);

    final updated = UserProfile(
      name: _nameCtrl.text.trim().isEmpty ? 'User' : _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text) ?? 25,
      heightCm: heightCm,
      weightKg: weightKg,
      isMale: _isMale,
      activityLevel: _activity,
      goal: _goal,
      customCalorieGoal:
          _useCustomCal ? double.tryParse(_customCalCtrl.text) : null,
    );

    await provider.updateProfile(updated);

    final gwInput = double.tryParse(_goalWeightCtrl.text);
    if (gwInput != null && gwInput > 0) {
      await provider.setGoalWeight(provider.toKg(gwInput));
    }

    if (mounted) {
      setState(() => _hasChanges = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile saved!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}

