import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/pattern.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final ApiService api;
  const LoginScreen({super.key, required this.api});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _looksLikeEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error =
          'ایمیل و رمز عبور را وارد کنید / Enter email and password');
      return;
    }
    if (!_looksLikeEmail(email)) {
      setState(() => _error = 'ایمیل معتبر وارد کنید / Enter a valid email');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await widget.api.postJson('/auth/login/', {
        'email': email,
        'password': password,
      });
      widget.api.setToken(data['access'] as String);

      if (!mounted) return;
      if (data['consent_required'] == true) {
        Navigator.of(context).pushReplacementNamed('/consent');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AuthBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.health_and_safety_rounded,
                        size: 64,
                        color: BaseTokens.accent,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'LifeReady',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: BaseTokens.textPrimary,
                          shadows: const [
                            Shadow(color: BaseTokens.accentGlow, blurRadius: 24),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'یاد بگیری. تصمیم بگیری. پاسخگو باش.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: BaseTokens.accent),
                      ),
                      const SizedBox(height: 36),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: BaseTokens.glassFill,
                          borderRadius: BorderRadius.circular(BaseTokens.radius),
                          border: Border.all(color: BaseTokens.glassBorder),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'ورود به سیستم / Login',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: BaseTokens.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _GlassInput(
                              controller: _emailController,
                              label: 'ایمیل / Email',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                              isEmail: true,
                            ),
                            const SizedBox(height: 16),
                            _GlassInput(
                              controller: _passwordController,
                              label: 'رمز عبور / Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscure,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: BaseTokens.textPrimary,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              _GlassMessage(
                                text: _error!,
                                icon: Icons.error_outline,
                                color: Colors.redAccent,
                              ),
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BaseTokens.accent,
                                  foregroundColor: BaseTokens.onAccent,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: BaseTokens.onAccent,
                                        ),
                                      )
                                    : const Text(
                                        'ورود / Login',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        RegisterScreen(api: widget.api),
                                  ),
                                );
                              },
                        child: const Text(
                          'حساب کاربری ندارید؟ ثبت نام / Create account',
                          style: TextStyle(
                            color: BaseTokens.accent,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextDirection textDirection;
  final TextInputType? keyboardType;
  final bool enabled;
  final Widget? suffixIcon;
  final bool isEmail;

  const _GlassInput({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.textDirection = TextDirection.rtl,
    this.keyboardType,
    this.enabled = true,
    this.suffixIcon,
    this.isEmail = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      enabled: enabled,
      textDirection: textDirection,
      autocorrect: false,
      enableSuggestions: !obscureText,
      autofillHints: isEmail ? [AutofillHints.email] : null,
      style: const TextStyle(
        color: BaseTokens.textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: BaseTokens.textPrimary),
        prefixIcon: Icon(icon, color: BaseTokens.accent, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.25),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.accent, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BaseTokens.glassBorder),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class _GlassMessage extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const _GlassMessage({
    required this.text,
    required this.icon,
    required this.color,
  });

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
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [BaseTokens.bgTop, BaseTokens.bgMid, BaseTokens.bgBottom],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
        ),
        CustomPaint(
          painter: PatternDotPainter(
            color: BaseTokens.patternDot,
            spacing: 28,
            radius: 0.9,
          ),
        ),
        CustomPaint(
          painter: PatternDiagonalPainter(
            color: BaseTokens.patternDot,
            spacing: 56,
          ),
        ),
      ],
    );
  }
}