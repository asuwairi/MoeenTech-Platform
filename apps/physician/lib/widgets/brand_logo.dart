import 'package:flutter/material.dart';

/// Green معينتك app mark (`assets/brand/app-icon.png`).
class BrandAppIcon extends StatelessWidget {
  const BrandAppIcon({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        'assets/brand/app-icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => ColoredBox(
          color: const Color(0xFFA1E1C3),
          child: SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: Text(
                'معينتك',
                style: TextStyle(
                  color: Color(0xFF3D248F),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
