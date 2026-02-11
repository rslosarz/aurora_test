import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../cubit/image_viewer_cubit.dart';

class ErrorContent extends StatelessWidget {
  const ErrorContent({
    required this.message,
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final errorColor = colorScheme.error;

    return Semantics(
      label: 'Error loading image. $message',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            label: 'Error icon',
            child: Icon(
              Icons.error_outline,
              size: AppConstants.errorIconSize,
              color: errorColor,
            ),
          ),
          const SizedBox(height: AppConstants.spacingAfterErrorIcon),
          Semantics(
            label: 'Error title',
            child: Text(
              'Error',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppConstants.spacingAfterErrorTitle),
          Semantics(
            label: message,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppConstants.spacingAfterErrorMessage),
          Semantics(
            label: 'Retry loading image',
            button: true,
            child: ElevatedButton.icon(
              onPressed: () => context.read<ImageViewerCubit>().retry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}
