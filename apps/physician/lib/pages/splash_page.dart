import 'dart:async';
import 'package:flutter/material.dart';
import '../colors/colors.dart';
import '../widgets/brand_logo.dart';
import 'onboarding_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandAppIcon(size: 112),
            const SizedBox(height: 20),
            const SizedBox(
              width: 140,
              child: LinearProgressIndicator(
                backgroundColor: AppColors.gray,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
