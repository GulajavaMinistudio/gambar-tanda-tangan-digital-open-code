import 'package:flutter/material.dart';

import '../../../app/responsive/responsive_container.dart';
import '../../../app/route_names.dart';
import '../../../app/theme/app_spacing.dart';

/// Splash Screen — surface pertama yang dilihat pengguna saat aplikasi dibuka.
///
/// Menampilkan logo, title, subtitle, dan loading indicator, kemudian
/// auto-navigates ke [AppRoutes.menu] setelah [_splashDuration].
/// Menggunakan [pushReplacementNamed] agar splash tidak masuk back stack.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const Duration _splashDuration = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _navigateToMenu();
  }

  Future<void> _navigateToMenu() async {
    await Future<void>.delayed(_splashDuration);
    if (!mounted) return;
    await Navigator.pushReplacementNamed(context, AppRoutes.menu);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          surface: ResponsiveSurface.mainMenu,
          child: _SplashContent(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private sub-widgets — satu class per tanggung jawab visual.
// ---------------------------------------------------------------------------

/// Konten splash terpusat: logo → tipografi → loading indicator.
class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _LogoCard(),
          SizedBox(height: AppSpacing.xl + AppSpacing.md), // 48dp
          _SplashTitle(),
          SizedBox(height: AppSpacing.sm),
          _SplashSubtitle(),
          SizedBox(height: 144),
          _SplashLoadingBar(),
        ],
      ),
    );
  }
}

/// Logo section — icon card berputar −3° dengan badge aksen dekoratif.
///
/// Menampilkan `assets/images/logo_placeholder.png` via [Image.asset].
/// Bila aset belum tersedia, fallback ke [Icons.draw_rounded] sesuai
/// ASSUMPTION-001 (plan §7). Ganti file PNG untuk update logo tanpa
/// perubahan kode.
class _LogoCard extends StatelessWidget {
  const _LogoCard();

  static const String _logoAssetPath = 'assets/images/logo_placeholder.png';
  static const double _cardSize = 144.0;
  static const double _cardRadius = 44.0;
  static const double _cardRotation = -0.052; // ~−3° dalam radian
  static const double _iconSize = 72.0;
  static const double _badgeSize = 52.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: _cardSize,
      height: _cardSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main logo card
          Transform.rotate(
            angle: _cardRotation,
            child: Container(
              width: _cardSize,
              height: _cardSize,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(_cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_cardRadius),
                child: Image.asset(
                  _logoAssetPath,
                  width: _cardSize,
                  height: _cardSize,
                  fit: BoxFit.contain,
                  // Fallback ke icon bila aset final belum tersedia.
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.draw_rounded,
                      size: _iconSize,
                      color: colorScheme.primary,
                    );
                  },
                ),
              ),
            ),
          ),
          // Decorative accent badge (top-right, slight overflow)
          Positioned(
            top: -8,
            right: -8,
            child: Container(
              width: _badgeSize,
              height: _badgeSize,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.edit_rounded,
                size: 24,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Title "Tanda Tangan Digital" — kata "Digital" diwarnai [ColorScheme.primary].
/// Menggunakan [TextTheme.headlineMedium] dari theme.
class _SplashTitle extends StatelessWidget {
  const _SplashTitle();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseStyle = Theme.of(
      context,
    ).textTheme.headlineMedium!.copyWith(color: colorScheme.onSurface);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Tanda Tangan ', style: baseStyle),
          TextSpan(
            text: 'Digital',
            style: baseStyle.copyWith(color: colorScheme.primary),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Subtitle deskriptif di bawah title.
/// Menggunakan [TextTheme.bodyLarge] dengan warna [ColorScheme.onSurfaceVariant].
class _SplashSubtitle extends StatelessWidget {
  const _SplashSubtitle();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      'Buat tanda tangan dengan cepat',
      style: Theme.of(
        context,
      ).textTheme.bodyLarge!.copyWith(color: colorScheme.onSurfaceVariant),
      textAlign: TextAlign.center,
    );
  }
}

/// Loading indicator beranimasi — batang linear 140dp berounded dengan warna primary.
/// [LinearProgressIndicator] tanpa value (indeterminate) sesuai spec TASK-001(d).
class _SplashLoadingBar extends StatelessWidget {
  const _SplashLoadingBar();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 140,
      child: LinearProgressIndicator(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        backgroundColor: colorScheme.primary.withValues(alpha: 0.08),
        valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
      ),
    );
  }
}
