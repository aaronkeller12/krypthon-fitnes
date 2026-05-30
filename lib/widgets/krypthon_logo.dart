import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class KrypthonLogo extends StatelessWidget {
  final double size;
  const KrypthonLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(size * 0.22),
            border: Border.all(color: AppColors.neonGreen, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.neonGreen.withOpacity(0.35),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              'K',
              style: TextStyle(
                color: AppColors.neonGreen,
                fontSize: size * 0.55,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.white, AppColors.neonGreen],
          ).createShader(bounds),
          child: Text(
            'KRYPTHON',
            style: TextStyle(
              color: AppColors.white,
              fontSize: size * 0.3,
              fontWeight: FontWeight.w900,
              letterSpacing: 6,
            ),
          ),
        ),
        Text(
          'FITNESS',
          style: TextStyle(
            color: AppColors.neonGreen,
            fontSize: size * 0.16,
            fontWeight: FontWeight.w600,
            letterSpacing: 8,
          ),
        ),
      ],
    );
  }
}
