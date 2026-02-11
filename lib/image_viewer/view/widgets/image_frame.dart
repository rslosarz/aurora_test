import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class ImageFrame extends StatelessWidget {
  const ImageFrame({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Semantics(
        label: 'Random image from Unsplash',
        image: true,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.imageBorderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: AppConstants.shadowOpacity,
                ),
                blurRadius: AppConstants.shadowBlurRadius,
                spreadRadius: AppConstants.shadowSpreadRadius,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.imageBorderRadius),
            child: child,
          ),
        ),
      ),
    );
  }
}
