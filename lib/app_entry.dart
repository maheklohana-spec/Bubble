import 'core/services/platform.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/auth/presentation/account_screen.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:bubble/features/splash/presentation/splash_screen.dart';
import 'package:bubble/features/onboarding/presentation/onboarding_screen.dart';

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});
  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  late final Timer _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      setState(() => _ready = true);
      if (signedIn) {
        final name = cloud!.auth.currentUser?.userMetadata?['name'];
        final displayName = name is String ? name.trim() : '';
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => displayName.isEmpty
                ? const AccountScreen(step: AccountStep.profile)
                : DashboardScreen(name: displayName),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300),
    child: _ready ? const OnboardingScreen() : const SplashScreen(),
  );
}
