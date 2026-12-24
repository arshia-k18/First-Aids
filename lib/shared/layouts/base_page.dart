import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifeready_mobile/shared/widgets/pattern.dart';

class BaseTokens {
  BaseTokens._();

  // 60% - background gradient (original brighter jade)
  static const Color bgTop = Color(0xFF05150F);
  static const Color bgMid = Color(0xFF082A21);
  static const Color bgBottom = Color(0xFF010504);

  // 30% - jade surfaces / glass tints
  static const Color glassFill = Color(0x2610B98A);
  static const Color glassBorder = Color(0x33A7F3D0);
  static const Color blobJade = Color(0x8C14785D);
  static const Color blobDeep = Color(0x990B4D3B);
  static const Color scrim = Color(0x66010504);

  // 10% - luminous mint accent
  static const Color accent = Color(0xFF5CFFC8);
  static const Color accentGlow = Color(0x995CFFC8);
  static const Color onAccent = Color(0xFF03211A);

  static const Color textPrimary = Color(0xFFEAFFF6);

  static const EdgeInsets pagePadding = EdgeInsets.all(20);
  static const double radius = 24;
  static const double maxContentWidth = 720;

  // Very faint pattern overlay
  static const Color patternDot = Color(0x145CFFC8);
}

class BasePage extends StatelessWidget {
  const BasePage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showBackButton = false,
    this.onBackButtonPressed,
    this.isLoading = false,
    this.padding = BaseTokens.pagePadding,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showBackButton;
  final VoidCallback? onBackButtonPressed;
  final bool isLoading;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        const _GlassBackground(),

        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _GlassAppBar(
            title: title,
            actions: actions,
            showBackButton: showBackButton,
            onBackButtonPressed: onBackButtonPressed,
          ),
          floatingActionButton: floatingActionButton == null
              ? null
              : Theme(
                  data: theme.copyWith(
                    floatingActionButtonTheme:
                        const FloatingActionButtonThemeData(
                      backgroundColor: BaseTokens.accent,
                      foregroundColor: BaseTokens.onAccent,
                      elevation: 6,
                    ),
                  ),
                  child: floatingActionButton!,
                ),
          bottomNavigationBar: bottomNavigationBar,
          body: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: BaseTokens.maxContentWidth,
                ),
                child: Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: BaseTokens.textPrimary),
                    child: IconTheme.merge(
                      data: const IconThemeData(color: BaseTokens.textPrimary),
                      child: body,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: IgnorePointer(
            ignoring: !isLoading,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: isLoading
                  ? const _GlassLoadingOverlay(key: ValueKey('loading'))
                  : const SizedBox.shrink(key: ValueKey('idle')),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassBackground extends StatelessWidget {
  const _GlassBackground();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, c) {
          final s = c.biggest.shortestSide;
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      BaseTokens.bgTop,
                      BaseTokens.bgMid,
                      BaseTokens.bgBottom,
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),

              // Faint dot pattern
              CustomPaint(
                painter: PatternDotPainter(
                  color: BaseTokens.patternDot,
                  spacing: 28,
                  radius: 0.9,
                ),
              ),

              // Faint diagonal lines
              CustomPaint(
                painter: PatternDiagonalPainter(
                  color: BaseTokens.patternDot,
                  spacing: 56,
                ),
              ),

              // Original 3 glow blobs
              Positioned(
                top: -s * 0.25,
                left: -s * 0.3,
                child: _Blob(size: s * 0.95, color: BaseTokens.blobJade),
              ),
              Positioned(
                top: c.maxHeight * 0.38,
                right: -s * 0.4,
                child: _Blob(size: s * 0.85, color: BaseTokens.blobDeep),
              ),
              Positioned(
                bottom: -s * 0.3,
                left: s * 0.1,
                child: _Blob(size: s * 0.8, color: BaseTokens.blobJade),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}

class _GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _GlassAppBar({
    required this.title,
    required this.showBackButton,
    this.actions,
    this.onBackButtonPressed,
  });

  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final VoidCallback? onBackButtonPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: BaseTokens.glassFill,
            border: Border(bottom: BorderSide(color: BaseTokens.glassBorder)),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            automaticallyImplyLeading: false,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            iconTheme: const IconThemeData(color: BaseTokens.textPrimary),
            actionsIconTheme: const IconThemeData(color: BaseTokens.textPrimary),
            leading: showBackButton
                ? IconButton(
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: onBackButtonPressed ??
                        () => Navigator.of(context).maybePop(),
                  )
                : null,
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sora(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: BaseTokens.textPrimary,
                shadows: const [
                  Shadow(color: BaseTokens.accentGlow, blurRadius: 14),
                ],
              ),
            ),
            actions: actions,
          ),
        ),
      ),
    );
  }
}

class _GlassLoadingOverlay extends StatelessWidget {
  const _GlassLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AbsorbPointer(
            child: Container(
              color: BaseTokens.scrim,
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: BaseTokens.glassFill,
                  borderRadius: BorderRadius.circular(BaseTokens.radius),
                  border: Border.all(color: BaseTokens.glassBorder),
                ),
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: BaseTokens.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}