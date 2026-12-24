import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';

class ScenarioHubPage extends StatelessWidget {
  final ApiService? api;
  const ScenarioHubPage({super.key, this.api});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: BaseTokens.accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: BaseTokens.accent, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: BaseTokens.accentGlow,
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.construction_rounded,
                size: 46,
                color: BaseTokens.accent,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'به‌زودی / Coming Soon',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: BaseTokens.textPrimary,
                shadows: [
                  Shadow(color: BaseTokens.accentGlow, blurRadius: 16),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'سناریوهای اضطراری و شبیه‌سازی‌های تصمیم‌گیری\nبه‌زودی در دسترس خواهند بود.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.8,
                color: BaseTokens.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Emergency scenarios and decision simulations\nare coming soon.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: BaseTokens.glassFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BaseTokens.glassBorder),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_empty_rounded,
                      color: BaseTokens.accent, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'در حال توسعه / Under development',
                    style: TextStyle(
                      fontSize: 13,
                      color: BaseTokens.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}