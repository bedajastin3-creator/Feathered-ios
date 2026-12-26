import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';

class FeatheredSplashScreen extends StatelessWidget {
  const FeatheredSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/images/ic_feathered_splash_logo.png',
                width: 112,
                height: 112,
                errorBuilder: (_, __, ___) => Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: c.primaryBlue,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 52),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'feathered',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: c.primaryBlue),
            ),
          ],
        ),
      ),
    );
  }
}
