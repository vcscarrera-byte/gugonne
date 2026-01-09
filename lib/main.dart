import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/theme.dart';
import 'features/shell/shell_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SimposioApp());
}

class SimposioApp extends StatelessWidget {
  const SimposioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GONNE',
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      home: ShellScreen(),
    );
  }
}
