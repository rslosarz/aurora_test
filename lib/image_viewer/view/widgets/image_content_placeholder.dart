import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../cubit/image_viewer_state.dart';
import 'another_button.dart';
import 'image_frame.dart';
import 'shimmer_placeholder.dart';

class ImageContentPlaceholder extends StatelessWidget {
  const ImageContentPlaceholder({
    required this.state,
    super.key,
  });

  final ImageViewerState state;

  @override
  Widget build(BuildContext context) {
    final isLoading = state is ImageViewerLoading || state is ImageViewerInitial;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Semantics(
              label: isLoading ? 'Loading image' : 'Image placeholder',
              liveRegion: true,
              child: const ImageFrame(
                child: ShimmerPlaceholder(),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spacingBetweenImageAndButton),
        AnotherButton(isLoading: isLoading),
      ],
    );
  }
}
