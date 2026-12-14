import 'package:flutter/material.dart';
import 'core/services/platform.dart';
import 'core/theme/bubble_theme.dart';
import 'app_entry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeCloud();
  } catch (_) {
    cloud = null;
  }
  runApp(const BubbleApp());
}

class BubbleApp extends StatelessWidget {
  const BubbleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bubble',
    debugShowCheckedModeBanner: false,
    theme: BubbleTheme.light,
    home: const AppEntry(),
  );
}
