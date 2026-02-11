sealed class ImageViewerState {
  const ImageViewerState();
  ImageViewerLoaded? get displayedLoaded;
}

final class ImageViewerInitial extends ImageViewerState {
  const ImageViewerInitial();

  @override
  ImageViewerLoaded? get displayedLoaded => null;
}

final class ImageViewerLoading extends ImageViewerState {
  final ImageViewerLoaded? lastLoaded;

  const ImageViewerLoading({this.lastLoaded});

  @override
  ImageViewerLoaded? get displayedLoaded => lastLoaded;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageViewerLoading &&
          runtimeType == other.runtimeType &&
          lastLoaded == other.lastLoaded;

  @override
  int get hashCode => lastLoaded.hashCode;
}

final class ImageViewerLoaded extends ImageViewerState {
  final String imageUrl;

  const ImageViewerLoaded({
    required this.imageUrl,
  });

  @override
  ImageViewerLoaded? get displayedLoaded => this;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageViewerLoaded &&
          runtimeType == other.runtimeType &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => imageUrl.hashCode;
}

final class ImageViewerError extends ImageViewerState {
  final String message;
  final ImageViewerLoaded? lastLoaded;

  const ImageViewerError(this.message, {this.lastLoaded});

  @override
  ImageViewerLoaded? get displayedLoaded => lastLoaded;

  // normally would use Equatable. But it's just one state.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageViewerError &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          lastLoaded == other.lastLoaded;

  @override
  int get hashCode => Object.hash(message, lastLoaded);
}
