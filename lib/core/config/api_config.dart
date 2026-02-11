class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://november7-730026606190.europe-west1.run.app';

  static const String randomImageEndpoint = '/image/';

  static const Duration connectTimeout = Duration(seconds: 10);

  static const Duration receiveTimeout = Duration(seconds: 10);

  static const int maxUrlValidationRetries = 5;

  static const Set<String> allowedImageHosts = {
    'images.unsplash.com',
  };
}
