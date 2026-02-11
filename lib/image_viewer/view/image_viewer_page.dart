import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_constants.dart';
import '../../services/image_service.dart';
import '../cubit/image_viewer_cubit.dart';
import '../cubit/image_viewer_state.dart';
import 'widgets/widgets.dart';

class ImageViewerPage extends StatelessWidget {
  const ImageViewerPage({
    super.key,
    this.cubit,
    this.imageService,
  });

  final ImageViewerCubit? cubit;
  final ImageService? imageService;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: const ImageViewerView(),
      );
    }
    return BlocProvider(
      create: (context) =>
          ImageViewerCubit(imageService: imageService)..fetchRandomImage(),
      child: const ImageViewerView(),
    );
  }
}

class ImageViewerView extends StatelessWidget {
  const ImageViewerView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImageViewerCubit, ImageViewerState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final loaded = state.displayedLoaded;
        return _ImageViewerScaffold(
          backgroundImageUrl: loaded?.imageUrl,
          child: _ContentBuilder(state: state),
        );
      },
    );
  }
}

class _ContentBuilder extends StatelessWidget {
  const _ContentBuilder({required this.state});

  final ImageViewerState state;

  @override
  Widget build(BuildContext context) {
    if (state is ImageViewerError) {
      return ErrorContent(message: (state as ImageViewerError).message);
    }
    final loaded = state.displayedLoaded;
    if (loaded != null && (state is ImageViewerLoaded || state is ImageViewerLoading)) {
      return ImageContent(
        imageUrl: loaded.imageUrl,
        currentState: state,
        showShimmerOverlay: state is ImageViewerLoading,
      );
    }
    return ImageContentPlaceholder(state: state);
  }
}

class _ImageViewerScaffold extends StatelessWidget {
  const _ImageViewerScaffold({
    required this.child,
    this.backgroundImageUrl,
  });

  final String? backgroundImageUrl;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final themeBackground = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: AppConstants.backgroundTransitionDuration,
            curve: Curves.easeInOut,
            color: themeBackground,
          ),
          if (backgroundImageUrl != null)
            _BlurredBackground(imageUrl: backgroundImageUrl!),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.pagePadding),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurredBackground extends StatelessWidget {
  const _BlurredBackground({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final overlayColor = brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.55)
        : Colors.black.withValues(alpha: 0.38);

    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(
          overlayColor,
          BlendMode.darken,
        ),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
