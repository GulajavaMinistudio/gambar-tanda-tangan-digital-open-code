import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ttd_digital/src/app/responsive/responsive_container.dart';

// Helper: pump ResponsiveContainer dengan ukuran layar virtual yang ditentukan.
//
// Menggunakan tester.view.physicalSize (bukan setSurfaceSize) karena lebih
// reliabel untuk mengontrol MediaQuery.sizeOf di Flutter 3.x. DPR di-set 1.0
// sehingga logical pixels == physical pixels.
Future<void> pumpContainer(
  WidgetTester tester, {
  required Size logicalSize,
  required ResponsiveSurface surface,
  required Widget child,
}) async {
  tester.view.physicalSize = logicalSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ResponsiveContainer(surface: surface, child: child),
      ),
    ),
  );
}

// Finder helper: cari ConstrainedBox yang merupakan descendant langsung dari
// ResponsiveContainer. Pendekatan ini menghindari false positive dari
// ConstrainedBox yang di-render oleh Scaffold atau MaterialApp.
Finder _constrainedInContainer() => find.descendant(
  of: find.byType(ResponsiveContainer),
  matching: find.byType(ConstrainedBox),
);

Finder _centerInContainer() => find.descendant(
  of: find.byType(ResponsiveContainer),
  matching: find.byType(Center),
);

void main() {
  // ── Smartphone (layar 360×800dp) ─────────────────────────────────────────
  // Smartphone path: ResponsiveContainer mengembalikan child langsung —
  // tidak ada Center atau ConstrainedBox yang ditambahkan.

  group('ResponsiveContainer — smartphone (360dp)', () {
    const logicalSize = Size(360, 800);

    testWidgets('child tampil di layar smartphone', (tester) async {
      await pumpContainer(
        tester,
        logicalSize: logicalSize,
        surface: ResponsiveSurface.mainMenu,
        child: const SizedBox(key: Key('content'), width: 200, height: 100),
      );
      expect(find.byKey(const Key('content')), findsOneWidget);
    });

    testWidgets(
      'tidak ada Center di dalam ResponsiveContainer pada smartphone',
      (tester) async {
        await pumpContainer(
          tester,
          logicalSize: logicalSize,
          surface: ResponsiveSurface.mainMenu,
          child: const SizedBox(key: Key('content')),
        );
        expect(_centerInContainer(), findsNothing);
      },
    );

    testWidgets(
      'tidak ada ConstrainedBox di dalam ResponsiveContainer pada smartphone',
      (tester) async {
        await pumpContainer(
          tester,
          logicalSize: logicalSize,
          surface: ResponsiveSurface.mainMenu,
          child: const SizedBox(key: Key('content')),
        );
        expect(_constrainedInContainer(), findsNothing);
      },
    );
  });

  // ── Tablet mainMenu (layar 800×1280dp) — max width 720dp ─────────────────

  group('ResponsiveContainer — tablet, surface mainMenu (800dp)', () {
    const logicalSize = Size(800, 1280);

    testWidgets('child tampil di layar tablet', (tester) async {
      await pumpContainer(
        tester,
        logicalSize: logicalSize,
        surface: ResponsiveSurface.mainMenu,
        child: const SizedBox(key: Key('content'), width: 200, height: 100),
      );
      expect(find.byKey(const Key('content')), findsOneWidget);
    });

    testWidgets('ada Center di dalam ResponsiveContainer pada tablet', (
      tester,
    ) async {
      await pumpContainer(
        tester,
        logicalSize: logicalSize,
        surface: ResponsiveSurface.mainMenu,
        child: const SizedBox(key: Key('content')),
      );
      expect(_centerInContainer(), findsOneWidget);
    });

    testWidgets(
      'ConstrainedBox di dalam ResponsiveContainer memiliki maxWidth 720dp',
      (tester) async {
        await pumpContainer(
          tester,
          logicalSize: logicalSize,
          surface: ResponsiveSurface.mainMenu,
          child: const SizedBox(key: Key('content')),
        );
        expect(_constrainedInContainer(), findsOneWidget);
        final box = tester.widget<ConstrainedBox>(_constrainedInContainer());
        expect(box.constraints.maxWidth, 720);
      },
    );
  });

  // ── Tablet workspace (layar 800×1280dp) — max width 840dp ────────────────

  group('ResponsiveContainer — tablet, surface workspace (800dp)', () {
    const logicalSize = Size(800, 1280);

    testWidgets(
      'ConstrainedBox di dalam ResponsiveContainer memiliki maxWidth 840dp',
      (tester) async {
        await pumpContainer(
          tester,
          logicalSize: logicalSize,
          surface: ResponsiveSurface.workspace,
          child: const SizedBox(key: Key('content')),
        );
        expect(_constrainedInContainer(), findsOneWidget);
        final box = tester.widget<ConstrainedBox>(_constrainedInContainer());
        expect(box.constraints.maxWidth, 840);
      },
    );
  });

  // ── Tablet sheet (layar 800×1280dp) — max width 560dp ────────────────────

  group('ResponsiveContainer — tablet, surface sheet (800dp)', () {
    const logicalSize = Size(800, 1280);

    testWidgets(
      'ConstrainedBox di dalam ResponsiveContainer memiliki maxWidth 560dp',
      (tester) async {
        await pumpContainer(
          tester,
          logicalSize: logicalSize,
          surface: ResponsiveSurface.sheet,
          child: const SizedBox(key: Key('content')),
        );
        expect(_constrainedInContainer(), findsOneWidget);
        final box = tester.widget<ConstrainedBox>(_constrainedInContainer());
        expect(box.constraints.maxWidth, 560);
      },
    );
  });

  // ── Tepat di breakpoint 600dp ─────────────────────────────────────────────

  group('ResponsiveContainer — tepat di breakpoint 600dp', () {
    // Layar 600dp dikategorikan tablet → ada Center dan ConstrainedBox.
    const logicalSize = Size(600, 1024);

    testWidgets('layar 600dp dikategorikan tablet — ada Center', (
      tester,
    ) async {
      await pumpContainer(
        tester,
        logicalSize: logicalSize,
        surface: ResponsiveSurface.mainMenu,
        child: const SizedBox(key: Key('content')),
      );
      expect(_centerInContainer(), findsOneWidget);
    });

    testWidgets('layar 600dp — ConstrainedBox maxWidth 720dp (mainMenu)', (
      tester,
    ) async {
      await pumpContainer(
        tester,
        logicalSize: logicalSize,
        surface: ResponsiveSurface.mainMenu,
        child: const SizedBox(key: Key('content')),
      );
      final box = tester.widget<ConstrainedBox>(_constrainedInContainer());
      expect(box.constraints.maxWidth, 720);
    });
  });
}
