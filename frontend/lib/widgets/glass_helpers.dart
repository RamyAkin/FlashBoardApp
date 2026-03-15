import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// ─── Internal shape descriptor ────────────────────────────────────────────────

class GlassShape {
  const GlassShape({
    required this.cornerRadius,
    required this.fallback,
  });

  final double cornerRadius;
  final OutlinedBorder fallback;
}

// ─── Public shape helpers (same names used throughout the codebase) ───────────

GlassShape liquidPill() => const GlassShape(
      cornerRadius: 999,
      fallback: StadiumBorder(),
    );

GlassShape liquidRounded(double radius) => GlassShape(
      cornerRadius: radius,
      fallback: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    );

GlassShape liquidCircle() => const GlassShape(
      cornerRadius: 999,
      fallback: OvalBorder(),
    );

// ─── Frosted glass (BackdropFilter – stable cross-platform fallback) ──────────

class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.child,
    required this.shape,
    this.blurSigma = 12,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1,
  });

  final Widget child;
  final OutlinedBorder shape;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final resolvedTint = tintColor ?? AppColors.accent.withValues(alpha: 0.12);
    final resolvedBorder = borderColor ?? AppColors.accent.withValues(alpha: 0.25);

    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape.copyWith(
              side: BorderSide(color: resolvedBorder, width: borderWidth),
            ),
            color: resolvedTint,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─── Glass wrapper ────────────────────────────────────────────────────────────

Widget glassWrap({
  required Widget child,
  required GlassShape shape,
  Color? tintColor,
  Color? borderColor,
  double borderWidth = 1,
}) {
  return FrostedGlass(
    shape: shape.fallback,
    tintColor: tintColor,
    borderColor: borderColor,
    borderWidth: borderWidth,
    child: child,
  );
}

// ─── Blend group ──────────────────────────────────────────────────────────────

Widget glassBlendGroup({required Widget child}) => child;
