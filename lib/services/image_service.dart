import 'package:dio/dio.dart';
import '../core/config/api_config.dart';
import 'image_service_exception.dart';

class ImageService {
  final Dio _dio;

  ImageService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: ApiConfig.connectTimeout,
                receiveTimeout: ApiConfig.receiveTimeout,
              ),
            );

  Future<String> fetchRandomImage() async {
    try {
      final response = await _dio.get(ApiConfig.randomImageEndpoint);

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        final url = data['url'] as String?;

        if (url == null || url.isEmpty) {
          throw ImageServiceException(
            'Invalid response: missing or empty URL',
          );
        }

        if (!_isAllowedImageUrl(url)) {
          throw ImageServiceException(
            'Invalid image URL received from server. Only HTTPS Unsplash image URLs are allowed.',
          );
        }

        return url;
      } else {
        throw ImageServiceException(
          'Invalid response: unexpected status code or format',
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ImageServiceException(
          'Request timed out. Please check your internet connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw ImageServiceException(
          'Unable to connect to the server. Please check your internet connection.',
        );
      } else {
        throw ImageServiceException(
          'Failed to fetch image: ${e.message ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw ImageServiceException(
        'Unexpected error: ${e.toString()}',
      );
    }
  }

  Future<bool> isImageUrlReachable(String url) async {
    try {
      if (!_isAllowedImageUrl(url)) {
        return false;
      }

      final uri = Uri.parse(url);
      final response = await _dio.headUri(
        uri,
        options: Options(
          followRedirects: true,
          validateStatus: (status) => status != null && status < 400,
        ),
      );
      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 400;
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }

  bool _isAllowedImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme != 'https') return false;
    return ApiConfig.allowedImageHosts.contains(uri.host);
  }
}
