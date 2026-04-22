import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy900,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Logo tile
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.gold600,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Text(
              'DriveHub',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Smart & secure car hire',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xB3FFFFFF),
              ),
            ),
            const Spacer(flex: 2),
            const SizedBox(
              width: 22, height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Color(0x80FFFFFF)),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Text(
              'Verified vendors · OTP protected',
              style: TextStyle(
                fontSize: 11,
                color: Color(0x66FFFFFF),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
