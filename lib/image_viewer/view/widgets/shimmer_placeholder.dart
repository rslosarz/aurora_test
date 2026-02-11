import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../../core/constants/app_constants.dart';

class ShimmerPlaceholder extends StatelessWidget {
  const ShimmerPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppConstants.shimmerBaseColorDark
        : AppConstants.shimmerBaseColorLight;
    return Shimmer(
      duration: AppConstants.shimmerAnimationDuration,
      interval: Duration.zero,
      color: AppConstants.shimmerSweepColor,
      colorOpacity: AppConstants.shimmerColorOpacity,
      direction: const ShimmerDirection.fromLTRB(),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: baseColor,
      ),
    );
  }
}
