import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/gemini_service.dart';
import '../services/preferences_service.dart';
import '../theme.dart';

class ApiKeyScreen extends StatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  State<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends State<ApiKeyScreen> {
  final _ctrl = TextEditingController();
  final _prefs = PreferencesService();
  final _gemini = GeminiService();

  bool _obscure = true;
  bool _testing = false;
  bool _saving = false;
  _KeyStatus _status = _KeyStatus.none;
  String? _existingKey;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final key = await _prefs.getApiKey();
    if (key != null && key.isNotEmpty) {
      setState(() {
        _existingKey = key;
        _ctrl.text = key;
        _status = _KeyStatus.saved;
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeroCard(),
          const SizedBox(height: 24),
          _buildStepsCard(),
          const SizedBox(height: 24),
          _buildKeyInput(),
          const SizedBox(height: 16),
          _buildStatusCard(),
          const SizedBox(height: 20),
          _buildActions(),
          if (_existingKey != null) ...[
            const SizedBox(height: 12),
            _buildRemoveButton(),
          ],
          const SizedBox(height: 32),
          _buildFreeInfo(),
        ],
      ),
    );
  }

  // ── Hero ──────────────────────────────────────────────────────────────────

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text('🤖', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Enable AI Features',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use Google Gemini to analyze food photos and descriptions. '
            'The free tier gives you 15 requests/minute — more than enough!',
            style: TextStyle(
              color: Colors.white.withAlpha(210),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Steps ─────────────────────────────────────────────────────────────────

  Widget _buildStepsCard() {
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
          const Text(
            'How to get your free API key',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          _step(1, 'Go to Google AI Studio',
              'aistudio.google.com', Icons.open_in_browser_rounded,
              onTap: () => _copyToClipboard('https://aistudio.google.com')),
          _step(2, 'Sign in with Google',
              'Use any Google account — it\'s free', Icons.account_circle_outlined),
          _step(3, 'Click "Get API Key"',
              'Then "Create API key in new project"', Icons.vpn_key_outlined),
          _step(4, 'Copy and paste the key below',
              'It starts with "AIza..."', Icons.content_paste_rounded),
        ],
      ),
    );
  }

  Widget _step(int num, String title, String subtitle, IconData icon,
      {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.calorieBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$num',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.calorieText,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: onTap != null
                          ? AppColors.primary
                          : AppColors.textMed,
                      decoration: onTap != null
                          ? TextDecoration.underline
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: AppColors.primary, size: 18),
        ],
      ),
    );
  }

  // ── Key input ─────────────────────────────────────────────────────────────

  Widget _buildKeyInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your API Key',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _ctrl,
          obscureText: _obscure,
          onChanged: (_) => setState(() => _status = _KeyStatus.none),
          decoration: InputDecoration(
            hintText: 'AIzaSy...',
            prefixIcon: const Icon(Icons.vpn_key_rounded,
                color: AppColors.primary, size: 20),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textMed,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                IconButton(
                  icon: const Icon(Icons.content_paste_rounded,
                      color: AppColors.textMed, size: 20),
                  onPressed: _pasteFromClipboard,
                  tooltip: 'Paste',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Status card ───────────────────────────────────────────────────────────

  Widget _buildStatusCard() {
    if (_status == _KeyStatus.none) return const SizedBox.shrink();

    final (color, bg, icon, msg) = switch (_status) {
      _KeyStatus.valid => (
          AppColors.fiberColor,
          AppColors.fiberBg,
          Icons.check_circle_rounded,
          '✅ API key is valid! AI features are ready.'
        ),
      _KeyStatus.invalid => (
          AppColors.bmiObese,
          const Color(0xFFFFE4E4),
          Icons.error_rounded,
          '❌ Invalid key. Check it and try again.'
        ),
      _KeyStatus.saved => (
          AppColors.primary,
          AppColors.calorieBg,
          Icons.vpn_key_rounded,
          '🔑 API key is saved and active.'
        ),
      _KeyStatus.none => (
          AppColors.textMed,
          AppColors.surfaceVariant,
          Icons.info_outline_rounded,
          ''
        ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _testing ? null : _testKey,
            icon: _testing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primary),
                  )
                : const Icon(Icons.wifi_tethering_rounded, size: 18),
            label: Text(_testing ? 'Testing...' : 'Test Key'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (_saving || _ctrl.text.isEmpty) ? null : _saveKey,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_rounded, size: 18),
            label: Text(_saving ? 'Saving...' : 'Save Key'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRemoveButton() {
    return TextButton.icon(
      onPressed: _removeKey,
      icon: const Icon(Icons.delete_outline_rounded,
          size: 18, color: AppColors.bmiObese),
      label: const Text(
        'Remove saved key',
        style: TextStyle(color: AppColors.bmiObese),
      ),
    );
  }

  // ── Free info ─────────────────────────────────────────────────────────────

  Widget _buildFreeInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🎁', style: TextStyle(fontSize: 18)),
              SizedBox(width: 8),
              Text(
                'Gemini Free Tier',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _infoRow('✅', '15 requests per minute'),
          _infoRow('✅', '1,500 requests per day'),
          _infoRow('✅', 'No credit card required'),
          _infoRow('✅', 'Your key stays on your device'),
          _infoRow('✅', 'Google\'s free tier — no cost to you'),
        ],
      ),
    );
  }

  Widget _infoRow(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMed,
            ),
          ),
        ],
      ),
    );
  }

  // ── Handlers ──────────────────────────────────────────────────────────────

  Future<void> _testKey() async {
    final key = _ctrl.text.trim();
    if (key.isEmpty) {
      _showSnack('Paste your API key first', isError: true);
      return;
    }
    setState(() => _testing = true);
    final valid = await _gemini.testApiKey(key);
    setState(() {
      _testing = false;
      _status = valid ? _KeyStatus.valid : _KeyStatus.invalid;
    });
  }

  Future<void> _saveKey() async {
    final key = _ctrl.text.trim();
    if (key.isEmpty) return;

    setState(() => _saving = true);
    await _prefs.setApiKey(key);
    setState(() {
      _saving = false;
      _existingKey = key;
      _status = _KeyStatus.saved;
    });
    _showSnack('API key saved! AI features are now active.');
  }

  Future<void> _removeKey() async {
    await _prefs.clearApiKey();
    setState(() {
      _ctrl.clear();
      _existingKey = null;
      _status = _KeyStatus.none;
    });
    _showSnack('API key removed');
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _ctrl.text = data!.text!.trim();
      setState(() => _status = _KeyStatus.none);
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showSnack('URL copied — open in your browser');
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.bmiObese : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

enum _KeyStatus { none, valid, invalid, saved }
