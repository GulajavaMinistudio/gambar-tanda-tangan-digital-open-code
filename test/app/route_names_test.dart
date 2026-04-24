import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/app/route_names.dart';

void main() {
  group('AppRoutes', () {
    test('splash route adalah /splash', () {
      expect(AppRoutes.splash, '/splash');
    });

    test('menu route adalah /menu', () {
      expect(AppRoutes.menu, '/menu');
    });

    test('workspace route adalah /workspace', () {
      expect(AppRoutes.workspace, '/workspace');
    });

    test('terdapat tepat 3 route constants', () {
      const routes = [AppRoutes.splash, AppRoutes.menu, AppRoutes.workspace];
      expect(routes.length, 3);
    });

    test('semua route diawali dengan /', () {
      expect(AppRoutes.splash, startsWith('/'));
      expect(AppRoutes.menu, startsWith('/'));
      expect(AppRoutes.workspace, startsWith('/'));
    });

    test('tidak ada route yang sama (unik)', () {
      final routes = {AppRoutes.splash, AppRoutes.menu, AppRoutes.workspace};
      expect(routes.length, 3);
    });
  });
}
