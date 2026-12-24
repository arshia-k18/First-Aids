import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

class ConsentScreen extends StatefulWidget {
  final ApiService api;
  const ConsentScreen({super.key, required this.api});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _isLoading = false;
  bool _consentGiven = false;
  String? _error;

  Future<void> _submitConsent() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await widget.api.postJson('/auth/consent/', {
        'consent_given': true,
        'consent_type': 'parental_social',
      });

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پذیرش والدین / Consent')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'پذیرش والدین / مدرسه',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'این برنامه برای آموزش کمک‌های اولیه است. '
                'برای استفاده از امکانات اجتماعی (جدول امتیاز کلاس و مدرسه)، '
                'باید پذیرش والدین یا مدرسه حاصل شود. '
                'چت متن آزاد وجود ندارد؛ نام مستعار و آواتار به صورت پیش‌فرض استفاده می‌شود. '
                'مسیر حذف داده در تنظیمات موجود است.',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Checkbox(
                    value: _consentGiven,
                    onChanged: _isLoading
                        ? null
                        : (v) => setState(() => _consentGiven = v ?? false),
                  ),
                  const Expanded(
                    child: Text('موافقم / I agree', textDirection: TextDirection.rtl),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading || !_consentGiven ? null : _submitConsent,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('تایید و ادامه / Confirm & Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}