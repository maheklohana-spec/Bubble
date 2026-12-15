import 'package:flutter/material.dart';
import 'package:bubble/core/widgets/bubble_logo.dart';
import 'package:bubble/core/theme/bubble_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 88,
                  backgroundColor: BubbleTheme.blush,
                  child: BubbleLogo(size: 146),
                ),
                const SizedBox(height: 24),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Bubble', style: type.displayMedium),
                ),
                const SizedBox(height: 12),
                Text(
                  'A little space for your safety.',
                  textAlign: TextAlign.center,
                  style: type.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
