import 'package:aurora_test/core/constants/app_constants.dart';
import 'package:aurora_test/image_viewer/cubit/image_viewer_cubit.dart';
import 'package:aurora_test/image_viewer/cubit/image_viewer_state.dart';
import 'package:aurora_test/services/image_service.dart';
import 'package:aurora_test/services/image_service_exception.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockImageService extends Mock implements ImageService {}

void main() {
  late MockImageService mockImageService;

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    mockImageService = MockImageService();
  });

  group('ImageViewerCubit', () {
    test('initial state is ImageViewerInitial', () {
      when(() => mockImageService.fetchRandomImage())
          .thenAnswer((_) async => 'https://example.com/image.jpg');
      when(() => mockImageService.isImageUrlReachable(any()))
          .thenAnswer((_) async => true);

      final cubit = ImageViewerCubit(imageService: mockImageService);

      expect(cubit.state, const ImageViewerInitial());
      cubit.close();
    });

    blocTest<ImageViewerCubit, ImageViewerState>(
      'emits [Loading, Loaded] when fetchRandomImage succeeds and URL is reachable',
      build: () {
        when(() => mockImageService.fetchRandomImage())
            .thenAnswer((_) async => 'https://example.com/image.jpg');
        when(() => mockImageService.isImageUrlReachable(any()))
            .thenAnswer((_) async => true);
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) => cubit.fetchRandomImage(),
      expect: () => [
        const ImageViewerLoading(),
        predicate<ImageViewerState>((state) {
          if (state is! ImageViewerLoaded) return false;
          return state.imageUrl == 'https://example.com/image.jpg';
        }),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'emits [Loading, Error] when fetchRandomImage throws ImageServiceException',
      build: () {
        when(() => mockImageService.fetchRandomImage()).thenThrow(
          ImageServiceException('Network error'),
        );
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) => cubit.fetchRandomImage(),
      expect: () => [
        const ImageViewerLoading(),
        const ImageViewerError('Network error'),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'emits [Loading, Error] when fetchRandomImage throws generic exception',
      build: () {
        when(() => mockImageService.fetchRandomImage())
            .thenThrow(Exception('Unknown'));
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) => cubit.fetchRandomImage(),
      expect: () => [
        const ImageViewerLoading(),
        predicate<ImageViewerState>((state) {
          if (state is! ImageViewerError) return false;
          return state.message.contains('unexpected error') &&
              state.message.contains('Unknown');
        }),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'emits [Loading, Error] when URL is not reachable after max retries',
      build: () {
        when(() => mockImageService.fetchRandomImage())
            .thenAnswer((_) async => 'https://example.com/broken.jpg');
        when(() => mockImageService.isImageUrlReachable(any()))
            .thenAnswer((_) async => false);
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) => cubit.fetchRandomImage(),
      expect: () => [
        const ImageViewerLoading(),
        const ImageViewerError(
          'Could not load a valid image after several attempts. Please try again.',
        ),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'retry() emits same as fetchRandomImage',
      build: () {
        when(() => mockImageService.fetchRandomImage())
            .thenAnswer((_) async => 'https://example.com/retry.jpg');
        when(() => mockImageService.isImageUrlReachable(any()))
            .thenAnswer((_) async => true);
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) => cubit.retry(),
      expect: () => [
        const ImageViewerLoading(),
        predicate<ImageViewerState>((state) {
          if (state is! ImageViewerLoaded) return false;
          return state.imageUrl == 'https://example.com/retry.jpg';
        }),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'handleImageLoadError schedules fetch and emits [Loading, Loaded] after delay',
      build: () {
        when(() => mockImageService.fetchRandomImage())
            .thenAnswer((_) async => 'https://example.com/new.jpg');
        when(() => mockImageService.isImageUrlReachable(any()))
            .thenAnswer((_) async => true);
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) {
        cubit.handleImageLoadError('https://example.com/failed.jpg');
      },
      wait: Duration(
        milliseconds: AppConstants.imageLoadErrorRetryDelay.inMilliseconds + 100,
      ),
      expect: () => [
        const ImageViewerLoading(),
        predicate<ImageViewerState>((state) {
          if (state is! ImageViewerLoaded) return false;
          return state.imageUrl == 'https://example.com/new.jpg';
        }),
      ],
    );

    blocTest<ImageViewerCubit, ImageViewerState>(
      'when Another returns same URL as current, retries until different image',
      build: () {
        var callCount = 0;
        when(() => mockImageService.fetchRandomImage()).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) return 'https://example.com/a.jpg';
          if (callCount == 2) return 'https://example.com/a.jpg'; // same as current
          return 'https://example.com/b.jpg';
        });
        when(() => mockImageService.isImageUrlReachable(any()))
            .thenAnswer((_) async => true);
        return ImageViewerCubit(imageService: mockImageService);
      },
      act: (cubit) async {
        await cubit.fetchRandomImage(); // initial load -> a.jpg
        await cubit.fetchRandomImage(); // Another: gets a.jpg (same), retries, gets b.jpg
      },
      expect: () => [
        predicate<ImageViewerState>((s) => s is ImageViewerLoading),
        predicate<ImageViewerState>((s) =>
            s is ImageViewerLoaded &&
            s.imageUrl == 'https://example.com/a.jpg'),
        predicate<ImageViewerState>((s) =>
            s is ImageViewerLoading &&
            s.lastLoaded?.imageUrl == 'https://example.com/a.jpg'),
        predicate<ImageViewerState>((s) =>
            s is ImageViewerLoaded &&
            s.imageUrl == 'https://example.com/b.jpg'),
      ],
    );

    test('handleImageLoadError does nothing when URL already in failed set', () async {
      when(() => mockImageService.fetchRandomImage())
          .thenAnswer((_) async => 'https://example.com/img.jpg');
      when(() => mockImageService.isImageUrlReachable(any()))
          .thenAnswer((_) async => true);

      final cubit = ImageViewerCubit(imageService: mockImageService);

      cubit.handleImageLoadError('https://example.com/failed1.jpg');
      cubit.handleImageLoadError('https://example.com/failed1.jpg');

      await Future.delayed(
        Duration(
          milliseconds:
              AppConstants.imageLoadErrorRetryDelay.inMilliseconds + 200,
        ),
      );

      verify(() => mockImageService.fetchRandomImage()).called(1);
      cubit.close();
    });
  });
}
