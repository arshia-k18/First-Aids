import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/pattern.dart';

class RegisterScreen extends StatefulWidget {
  final ApiService api;
  const RegisterScreen({super.key, required this.api});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _codeSent = false;
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _looksLikeEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'ایمیل را وارد کنید / Enter your email');
      return;
    }
    if (!_looksLikeEmail(email)) {
      setState(() => _error = 'ایمیل معتبر وارد کنید / Enter a valid email');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _info = null;
    });

    try {
      await widget.api.postJson('/auth/send-code/', {'email': email});
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _isLoading = false;
        _info = 'کد تایید به ایمیل شما ارسال شد / Code sent to your email';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final pass = _passwordController.text;
    final confirm = _confirmController.text;

    if (email.isEmpty || code.isEmpty || pass.isEmpty) {
      setState(() => _error = 'همه فیلدها را پر کنید / Fill all fields');
      return;
    }
    if (!_looksLikeEmail(email)) {
      setState(() => _error = 'ایمیل معتبر وارد کنید / Enter a valid email');
      return;
    }
    if (code.length != 6) {
      setState(() => _error = 'کد باید ۶ رقمی باشد / Code must be 6 digits');
      return;
    }
    if (pass != confirm) {
      setState(() =>
          _error = 'رمز عبور و تکرار آن یکسان نیستند / Passwords do not match');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _info = null;
    });

    try {
      await widget.api.postJson('/auth/verify-code/', {
        'email': email,
        'code': code,
      });

      final data = await widget.api.postJson('/auth/register/', {
        'email': email,
        'password': pass,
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
                        Icons.person_add_alt_1_rounded,
                        size: 56,
                        color: BaseTokens.accent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'ثبت نام / Register',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: BaseTokens.textPrimary,
                          shadows: const [
                            Shadow(color: BaseTokens.accentGlow, blurRadius: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ایجاد حساب کاربری جدید در LifeReady',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: BaseTokens.accent),
                      ),
                      const SizedBox(height: 28),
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
                            _GlassInput(
                              controller: _emailController,
                              label: 'ایمیل / Email',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                              isEmail: true,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _isLoading ? null : _sendCode,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: BaseTokens.accent,
                                side: const BorderSide(color: BaseTokens.accent),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                _codeSent
                                    ? 'ارسال مجدد کد / Resend code'
                                    : 'ارسال کد تایید / Send verification code',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _GlassInput(
                              controller: _codeController,
                              label: 'کد ۶ رقمی / 6-digit code',
                              icon: Icons.verified_outlined,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                            ),
                            const SizedBox(height: 16),
                            _GlassInput(
                              controller: _passwordController,
                              label: 'رمز عبور / Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePass,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePass
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: BaseTokens.textPrimary,
                                ),
                                onPressed: () => setState(
                                    () => _obscurePass = !_obscurePass),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _GlassInput(
                              controller: _confirmController,
                              label: 'تکرار رمز عبور / Confirm Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscureConfirm,
                              textDirection: TextDirection.ltr,
                              enabled: !_isLoading,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: BaseTokens.textPrimary,
                                ),
                                onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                            if (_info != null) ...[
                              const SizedBox(height: 16),
                              _GlassMessage(
                                text: _info!,
                                icon: Icons.info_outline,
                                color: BaseTokens.accent,
                              ),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              _GlassMessage(
                                text: _error!,
                                icon: Icons.error_outline,
                                color: Colors.redAccent,
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _register,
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
                                        'ثبت نام / Register',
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
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text(
                          'قبلاً حساب دارید؟ ورود / Already have an account? Login',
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