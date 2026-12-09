import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'screens/firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/theme/pastel_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: kIsWeb ? firebaseOptionsWeb : firebaseOptionsAndroid,
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: PastelTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}