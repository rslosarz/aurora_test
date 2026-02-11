import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../cubit/image_viewer_cubit.dart';

class AnotherButton extends StatelessWidget {
  const AnotherButton({
    required this.isLoading,
    super.key,
  });

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Load another random image',
      hint: isLoading ? 'Loading. Button disabled.' : null,
      button: true,
      enabled: !isLoading,
      child: ElevatedButton.icon(
        onPressed: isLoading
            ? null
            : () => context.read<ImageViewerCubit>().fetchRandomImage(),
        icon: const Icon(Icons.refresh),
        label: const Text('Another'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            AppConstants.minTouchTargetSize,
            AppConstants.minTouchTargetSize,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.buttonHorizontalPadding,
            vertical: AppConstants.buttonVerticalPadding,
          ),
          textStyle: const TextStyle(fontSize: AppConstants.buttonFontSize),
        ),
      ),
    );
  }
}
