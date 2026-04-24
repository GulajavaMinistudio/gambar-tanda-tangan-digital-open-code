import 'package:flutter/material.dart';

import '../../about/presentation/about_sheet.dart';
import '../../help/presentation/help_sheet.dart';
import '../../../app/responsive/responsive_container.dart';
import '../../../app/route_names.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';

/// Halaman utama hub aplikasi TTDigital.
///
/// Menghubungkan pengguna ke workspace, help, dan about. Layout mengikuti
/// wireframe spec §4.6 MainMenuPage: Top App Bar, Hero Card, Primary Action
/// Card, dan Support Card. Portrait-only, tablet satu kolom terpusat 720dp.
class MainMenuPage extends StatelessWidget {
  const MainMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tanda Tangan Digital')),
      body: const SafeArea(
        child: ResponsiveContainer(
          surface: ResponsiveSurface.mainMenu,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroCard(),
                  SizedBox(height: AppSpacing.lg),
                  _PrimaryActionCard(),
                  SizedBox(height: AppSpacing.lg),
                  _SupportCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hero card — visual anchor di bagian atas Main Menu.
///
/// Menampilkan ikon ilustratif, title aplikasi, dan tagline singkat.
/// Background menggunakan [ColorScheme.primaryContainer] agar kontras
/// dengan surface halaman (REQ-VIS-010, TASK-003, TASK-004).
class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: AppElevation.card,
      color: colorScheme.primaryContainer,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.draw_rounded,
              size: 48.0,
              color: colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tanda Tangan Digital',
              style: textTheme.headlineMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Buat tanda tangan dengan cepat dan ringan',
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary action card — CTA utama menuju workspace.
///
/// Berisi title, subtitle, dan [FilledButton] "Mulai" yang menavigasi ke
/// [AppRoutes.workspace] via [Navigator.pushNamed] (CON-002). Button
/// menggunakan [FilledButton] Material 3 agar paling dominan secara visual
/// (REQ-002, TASK-007).
class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: AppElevation.soft,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Buat Tanda Tangan', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text('Mulai menggambar di workspace', style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.workspace),
                child: const Text('Mulai'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Support card — akses bantuan dan informasi aplikasi.
///
/// Berisi dua [OutlinedButton] yang membuka [HelpSheet] dan [AboutSheet]
/// sebagai modal bottom sheet (TASK-010, TASK-011, Plan 12).
class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: AppElevation.soft,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bantuan', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Cara pakai singkat', style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                OutlinedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const HelpSheet(),
                  ),
                  child: const Text('Lihat Bantuan'),
                ),
                OutlinedButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const AboutSheet(),
                  ),
                  child: const Text('Tentang Aplikasi'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
