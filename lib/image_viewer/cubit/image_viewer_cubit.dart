import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/api_config.dart';
import '../../core/constants/app_constants.dart';
import '../../services/image_service.dart';
import '../../services/image_service_exception.dart';
import '../cubit/image_viewer_state.dart';

class ImageViewerCubit extends Cubit<ImageViewerState> {
  final ImageService _imageService;
  final Set<String> _failedUrls = {};
  bool _isRetryingImageLoad = false;
  Timer? _failedUrlsClearTimer;
  Timer? _imageLoadErrorRetryTimer;

  ImageViewerCubit({ImageService? imageService})
      : _imageService = imageService ?? ImageService(),
        super(const ImageViewerInitial());

  Future<void> fetchRandomImage() async {
    await _fetchRandomImageWithValidation(0);
  }

  Future<void> _fetchRandomImageWithValidation(int retryCount) async {
    final currentLoaded = state is ImageViewerLoaded
        ? state as ImageViewerLoaded
        : null;
    final currentImageUrl = currentLoaded?.imageUrl;

    emit(ImageViewerLoading(lastLoaded: currentLoaded));

    try {
      String imageUrl = await _imageService.fetchRandomImage();
      var sameImageRetries = 0;

      while (currentImageUrl != null &&
          imageUrl == currentImageUrl &&
          sameImageRetries < AppConstants.maxSameImageRetries) {
        sameImageRetries++;
        imageUrl = await _imageService.fetchRandomImage();
      }

      final reachable = await _imageService.isImageUrlReachable(imageUrl);
      if (!reachable) {
        if (retryCount < ApiConfig.maxUrlValidationRetries) {
          await _fetchRandomImageWithValidation(retryCount + 1);
          return;
        }
        final lastLoaded = state is ImageViewerLoading
            ? (state as ImageViewerLoading).lastLoaded
            : null;
        _isRetryingImageLoad = false;
        emit(
          ImageViewerError(
            'Could not load a valid image after several attempts. Please try again.',
            lastLoaded: lastLoaded,
          ),
        );
        _scheduleFailedUrlsClear();
        return;
      }

      emit(ImageViewerLoaded(imageUrl: imageUrl));
      _failedUrls.clear();
      _isRetryingImageLoad = false;
    } on ImageServiceException catch (e) {
      final lastLoaded = state is ImageViewerLoading
          ? (state as ImageViewerLoading).lastLoaded
          : null;
      _isRetryingImageLoad = false;
      emit(ImageViewerError(e.message, lastLoaded: lastLoaded));
      _scheduleFailedUrlsClear();
    } catch (e) {
      final lastLoaded = state is ImageViewerLoading
          ? (state as ImageViewerLoading).lastLoaded
          : null;
      _isRetryingImageLoad = false;
      emit(ImageViewerError('An unexpected error occurred: ${e.toString()}', lastLoaded: lastLoaded));
      _scheduleFailedUrlsClear();
    }
  }

  void _scheduleFailedUrlsClear() {
    _failedUrlsClearTimer?.cancel();
    _failedUrlsClearTimer = Timer(AppConstants.retryFlagResetDelay, () {
      _failedUrls.clear();
      _failedUrlsClearTimer = null;
    });
  }

  void handleImageLoadError(String url) {
    if (_failedUrls.contains(url) || _isRetryingImageLoad) {
      return;
    }

    _failedUrls.add(url);
    _isRetryingImageLoad = true;

    _imageLoadErrorRetryTimer?.cancel();
    _imageLoadErrorRetryTimer = Timer(AppConstants.imageLoadErrorRetryDelay, () {
      if (_isRetryingImageLoad) {
        fetchRandomImage();
      }
      _imageLoadErrorRetryTimer = null;
    });
  }

  @override
  Future<void> close() {
    _failedUrlsClearTimer?.cancel();
    _imageLoadErrorRetryTimer?.cancel();
    return super.close();
  }

  Future<void> retry() => fetchRandomImage();
}
