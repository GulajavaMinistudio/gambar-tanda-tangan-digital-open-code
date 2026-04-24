import 'package:flutter/material.dart';

import 'breakpoints.dart';
import 'layout_tokens.dart';

/// Widget wrapper responsif yang membatasi lebar konten dan me-center-nya
/// pada tablet portrait, sesuai spec-design-visual-direction §4.4.
///
/// Gunakan widget ini sebagai pembungkus body pada seluruh surface v1 yang
/// membutuhkan responsive container (Main Menu, Workspace, Save Sheet, Help,
/// About). Widget ini menggunakan [MediaQuery.sizeOf] untuk menentukan
/// [DeviceCategory] dan menerapkan max width dari [LayoutTokens] secara
/// otomatis.
///
/// **Perilaku per device:**
/// - **Smartphone** (`< 600dp`): child ditampilkan tanpa batasan lebar —
///   content bentang penuh sesuai ukuran layar.
/// - **Tablet** (`>= 600dp`): child dibatasi max width sesuai [surface] dan
///   di-center secara horizontal.
///
/// Contoh pakai:
/// ```dart
/// // Di body halaman Main Menu:
/// ResponsiveContainer(
///   surface: ResponsiveSurface.mainMenu,
///   child: MyContent(),
/// )
/// ```
///
/// Widget ini menggunakan [MediaQuery.sizeOf] (bukan [MediaQuery.of]) untuk
/// menghindari rebuild yang tidak perlu akibat perubahan insets atau padding.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.surface,
    required this.child,
  });

  /// Menentukan max width yang akan dipakai (lihat [LayoutTokens]).
  final ResponsiveSurface surface;

  /// Konten yang akan di-wrap oleh container responsif ini.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final category = resolveCategory(width);
    final tokens = LayoutTokens.of(category);
    final maxWidth = _maxWidthFor(tokens);

    // Pada smartphone, hindari Center + ConstrainedBox — kembalikan child
    // langsung untuk menghindari overhead widget yang tidak diperlukan.
    if (maxWidth == double.infinity) return child;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }

  double _maxWidthFor(LayoutTokens tokens) {
    return switch (surface) {
      ResponsiveSurface.mainMenu => tokens.mainMenuMaxWidth,
      ResponsiveSurface.workspace => tokens.workspaceMaxWidth,
      ResponsiveSurface.sheet => tokens.sheetMaxWidth,
    };
  }
}

/// Enum yang mengidentifikasi surface mana yang menggunakan
/// [ResponsiveContainer], sebagai penentu max width yang akan diterapkan.
enum ResponsiveSurface {
  /// Main Menu — max width `720dp` pada tablet (spec §4.4).
  mainMenu,

  /// Signature Workspace — max width `840dp` pada tablet (spec §4.4).
  workspace,

  /// Save Sheet, Help, About — max width `560dp` pada tablet (spec §4.4).
  sheet,
}
