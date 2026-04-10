import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class FixItLogo extends StatelessWidget {
  const FixItLogo({super.key, this.size = 96, this.showText = true});

  final double size;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppTheme.brand,
            borderRadius: BorderRadius.circular(size * 0.22),
            boxShadow: [
              BoxShadow(
                color: AppTheme.brand.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Icon(Icons.home_repair_service_rounded, size: size * 0.55, color: Colors.white),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'FixIt',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
        ],
      ],
    );
  }
}

