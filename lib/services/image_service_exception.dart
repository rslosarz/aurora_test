class ImageServiceException implements Exception {
  final String message;

  ImageServiceException(this.message);

  @override
  String toString() => message;
}
