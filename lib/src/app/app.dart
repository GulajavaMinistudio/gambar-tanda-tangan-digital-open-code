import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../features/main_menu/presentation/main_menu_page.dart';
import '../features/signature_workspace/presentation/signature_workspace_page.dart';
import '../features/splash/presentation/splash_page.dart';
import 'route_names.dart';
import 'theme/theme.dart';

// Plan 3 — Navigation & Routing
// Surface overlay (Help, About, Color Picker, Save Sheet) TIDAK memiliki route
// terdaftar. Mereka ditampilkan sebagai showModalBottomSheet() atau showDialog()
// dari halaman pemanggil sesuai GUD-FLW-001.

/// Entry point widget utama aplikasi TTDigital.
///
/// [ScreenUtilInit] membungkus [MaterialApp] untuk mengaktifkan font scaling
/// via `.sp` dan radius scaling via `.r` berdasarkan referensi desain 360×800.
///
/// **Batasan penggunaan ScreenUtil (REQ-ARC-012, CON-ARC-005)**:
/// - ✅ `.sp` untuk font size scaling
/// - ✅ `.r` untuk radius scaling
/// - ❌ `.w` / `.h` untuk structural layout — gunakan `LayoutBuilder`/`MediaQuery`
///
/// Token ScreenUtil hanya diakses melalui [AppDimens], bukan dipanggil langsung
/// di widget.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Referensi desain: smartphone Android standar 360×800dp.
      designSize: const Size(360, 800),
      // minTextAdapt: font tidak mengecil di bawah desain referensi.
      minTextAdapt: true,
      // splitScreenMode: false — app portrait-only, split screen tidak didukung v1.
      splitScreenMode: false,
      builder: (context, _) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.splash,
        debugShowCheckedModeBanner: false,
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.menu: (_) => const MainMenuPage(),
          AppRoutes.workspace: (_) => const SignatureWorkspacePage(),
        },
      ),
    );
  }
}
