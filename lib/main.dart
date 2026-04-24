import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:ttd_digital/src/app/app.dart';

Future<void> main() async {
  // Harus dipanggil sebelum semua operasi platform-channel.
  WidgetsFlutterBinding.ensureInitialized();

  // TASK-010: Lock orientasi portrait-only sesuai REQ-VIS-007 / CON-003.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // TASK-011: Edge-to-edge — app merender di bawah status bar dan
  // navigation bar sesuai REQ-ARC-013.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      systemNavigationBarColor: Color(0x00000000),
    ),
  );

  runApp(const App());
}
