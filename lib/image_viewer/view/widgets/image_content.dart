import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../cubit/image_viewer_cubit.dart';
import '../../cubit/image_viewer_state.dart';
import 'another_button.dart';
import 'image_frame.dart';
import 'shimmer_placeholder.dart';

class ImageContent extends StatelessWidget {
  const ImageContent({
    required this.imageUrl,
    required this.currentState,
    this.showShimmerOverlay = false,
    super.key,
  });

  final String imageUrl;
  final ImageViewerState currentState;
  final bool showShimmerOverlay;

  @override
  Widget build(BuildContext context) {
    final isLoading = currentState is ImageViewerLoading;

    Widget imageWidget = SizedBox.expand(
      key: ValueKey<String>(imageUrl),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const ShimmerPlaceholder(),
        errorWidget: (context, url, error) => _ImageLoadErrorPlaceholder(
          url: url,
          cubit: context.read<ImageViewerCubit>(),
        ),
        fadeInDuration: AppConstants.imageFadeInDuration,
        fadeOutDuration: AppConstants.imageFadeOutDuration,
      ),
    );

    Widget imageChild = imageWidget;

    if (showShimmerOverlay) {
      imageChild = Stack(
        fit: StackFit.expand,
        children: [
          imageChild,
          Positioned.fill(
            child: Semantics(
              label: 'Loading new image',
              liveRegion: true,
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.imageBorderRadius),
                  child: Shimmer(
                    duration: AppConstants.shimmerAnimationDuration,
                    interval: Duration.zero,
                    color: AppConstants.shimmerSweepColor,
                    colorOpacity: AppConstants.shimmerOverlayOpacity,
                    direction: const ShimmerDirection.fromLTRB(),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ImageFrame(
                child: AnimatedSwitcher(
                  duration: AppConstants.backgroundTransitionDuration,
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: <Widget>[
                        ...previousChildren,
                        ...? (currentChild != null ? [currentChild] : null),
                      ],
                    );
                  },
                  child: imageChild,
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

class _ImageLoadErrorPlaceholder extends StatefulWidget {
  const _ImageLoadErrorPlaceholder({
    required this.url,
    required this.cubit,
  });

  final String url;
  final ImageViewerCubit cubit;

  @override
  State<_ImageLoadErrorPlaceholder> createState() =>
      _ImageLoadErrorPlaceholderState();
}

class _ImageLoadErrorPlaceholderState extends State<_ImageLoadErrorPlaceholder> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.cubit.handleImageLoadError(widget.url);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const ShimmerPlaceholder();
}
