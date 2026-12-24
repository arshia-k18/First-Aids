import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';

class ProfilePage extends StatefulWidget {
  final ApiService? api;
  const ProfilePage({super.key, this.api});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _me;
  bool _isLoading = true;
  bool _saving = false;
  String? _error;
  String? _savedMessage;
  late final ApiService _api;

  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _gradeController = TextEditingController();
  final _cityController = TextEditingController();
  String _gender = "";

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiService();
    _loadMe();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _gradeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    setState(() => _isLoading = true);
    try {
      final data =
          await _api.getJson('/auth/me/').timeout(const Duration(seconds: 60));
      if (mounted) {
        setState(() {
          _me = data;
          _fullNameController.text = (data['full_name'] ?? '') as String;
          _ageController.text = (data['age'] ?? '').toString();
          _gradeController.text = (data['grade'] ?? '').toString();
          _cityController.text = (data['city'] ?? '') as String;
          _gender = (data['gender'] ?? '') as String;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _me = null;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
      _savedMessage = null;
    });

    try {
      final payload = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'gender': _gender,
        'city': _cityController.text.trim(),
      };

      final ageText = _ageController.text.trim();
      if (ageText.isNotEmpty) {
        final age = int.tryParse(ageText);
        if (age == null || age < 1 || age > 120) {
          throw Exception('سن معتبر وارد کنید / Enter valid age');
        }
        payload['age'] = age;
      } else {
        payload['age'] = null;
      }

      final gradeText = _gradeController.text.trim();
      if (gradeText.isNotEmpty) {
        payload['grade'] = int.tryParse(gradeText) ?? 0;
      } else {
        payload['grade'] = null;
      }

      final data = await _api.putJson('/auth/me/', payload);
      if (!mounted) return;
      setState(() {
        _me = data;
        _saving = false;
        _savedMessage = 'اطلاعات ذخیره شد / Saved';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _saving = false;
      });
    }
  }

  void _logout() {
    _api.clearToken();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: BaseTokens.accent));
    }

    final fullName = (_me?['full_name'] as String?)?.trim();
    final email = (_me?['email'] as String?)?.trim() ?? '—';
    final role = _me?['role'] as String? ?? 'student';

    final displayName = (fullName != null && fullName.isNotEmpty)
        ? fullName
        : (email.contains('@') ? email.split('@').first : 'کاربر / User');

    return RefreshIndicator(
      onRefresh: _loadMe,
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        children: [
          const GlowHeader(
            title: 'پروفایل / Profile',
            subtitle: 'اطلاعات شخصی خود را مدیریت کنید',
            icon: Icons.person_rounded,
          ),
          const SizedBox(height: 16),

          // Header card
          GlassCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: BaseTokens.accent.withValues(alpha: 0.25),
                  child: Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: BaseTokens.accent,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: BaseTokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.white70),
                        textDirection: TextDirection.ltr,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'نقش / Role: $role',
                        style: const TextStyle(
                            fontSize: 12, color: BaseTokens.accent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Personal info
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'اطلاعات شخصی / Personal Information',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BaseTokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  controller: _fullNameController,
                  label: 'نام کامل / Full name',
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  controller: _ageController,
                  label: 'سن / Age',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _ProfileDropdown(
                  label: 'جنسیت / Gender',
                  value: _gender.isEmpty ? null : _gender,
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('مرد / Male')),
                    DropdownMenuItem(value: 'female', child: Text('زن / Female')),
                    DropdownMenuItem(value: 'other', child: Text('دیگر / Other')),
                  ],
                  onChanged: (v) => setState(() => _gender = v ?? ''),
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  controller: _gradeController,
                  label: 'پایه تحصیلی / Grade',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  controller: _cityController,
                  label: 'شهر / City',
                ),
                const SizedBox(height: 12),
                TextField(
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'مدرسه / School (به‌زودی / Coming soon)',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.school_outlined,
                        color: BaseTokens.accent, size: 20),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.25),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: BaseTokens.glassBorder),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: BaseTokens.glassBorder),
                    ),
                    border:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _MsgBox(
                      text: _error!,
                      color: Colors.redAccent,
                      icon: Icons.error_outline),
                ],
                if (_savedMessage != null) ...[
                  const SizedBox(height: 12),
                  _MsgBox(
                      text: _savedMessage!,
                      color: BaseTokens.accent,
                      icon: Icons.check_circle_outline),
                ],
                const SizedBox(height: 16),
                AccentButton(
                  label: 'ذخیره تغییرات / Save changes',
                  icon: Icons.save_outlined,
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: OutlinedButton.icon(
              onPressed: _saving ? null : _logout,
              icon: const Icon(Icons.logout, color: BaseTokens.accent),
              label: const Text(
                'خروج از حساب / Logout',
                style: TextStyle(color: BaseTokens.accent),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BaseTokens.accent),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  const _ProfileField({
    required this.controller,
    required this.label,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: BaseTokens.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: BaseTokens.textPrimary),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.25),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.accent, width: 2),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _ProfileDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  const _ProfileDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      dropdownColor: BaseTokens.bgMid,
      style: const TextStyle(color: BaseTokens.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: BaseTokens.textPrimary),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.25),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.accent, width: 2),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _MsgBox extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const _MsgBox({required this.text, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}