import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final EdgeInsets margin;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: BaseTokens.glassFill,
        borderRadius: BorderRadius.circular(BaseTokens.radius),
        border: Border.all(color: BaseTokens.glassBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
    final widget = ClipRRect(
      borderRadius: BorderRadius.circular(BaseTokens.radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: content,
      ),
    );
    if (onTap == null) {
      return Padding(padding: margin, child: widget);
    }
    return Padding(
      padding: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(BaseTokens.radius),
          onTap: onTap,
          child: widget,
        ),
      ),
    );
  }
}

class GlowHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool center;

  const GlowHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.center = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Icon(icon, size: 44, color: BaseTokens.accent),
          ),
        Text(
          title,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: BaseTokens.textPrimary,
            shadows: [Shadow(color: BaseTokens.accentGlow, blurRadius: 24)],
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(fontSize: 13, color: BaseTokens.accent),
          ),
        ],
      ],
    );
  }
}

class AccentButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const AccentButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: BaseTokens.accent,
          foregroundColor: BaseTokens.onAccent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: BaseTokens.onAccent,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
      ),
    );
  }
}