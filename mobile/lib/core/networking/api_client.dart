import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import 'response_cache.dart';

class ApiResponse<T> {
  const ApiResponse(this.data, {this.meta = const {}, this.fromCache = false});
  final T data;
  final Map<String, dynamic> meta;
  final bool fromCache;
}

/// Supplies a fresh Firebase ID token (refreshing when needed) and the current user id.
abstract class TokenProvider {
  Future<String?> idToken({bool forceRefresh = false});
  String? get currentUserId;
  Future<void> onUnauthenticated();
}

/// REST client for the AutoCare API: auth header, envelope unwrapping, error mapping,
/// single retry after a token refresh, duplicate in-flight GET collapsing and offline cache.
class ApiClient {
  ApiClient({required String baseUrl, required this.tokens, required this.cache, Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 25),
              sendTimeout: const Duration(seconds: 60),
              responseType: ResponseType.json,
            ));

  final Dio _dio;
  final TokenProvider tokens;
  final ResponseCache cache;
  final Map<String, Future<ApiResponse<dynamic>>> _inFlight = {};

  Future<ApiResponse<dynamic>> get(String path, {Map<String, Object?>? query, bool useCache = true}) {
    final q = <String, Object?>{...?query}..removeWhere((_, v) => v == null || v == '');
    final key = '$path?${Uri(queryParameters: q.map((k, v) => MapEntry(k, '$v'))).query}';
    return _inFlight[key] ??= _send('GET', path, query: q, cacheKey: useCache ? key : null).whenComplete(() {
      // Block body on purpose: returning the removed future would make whenComplete wait on itself.
      _inFlight.remove(key);
    });
  }

  Future<ApiResponse<dynamic>> post(String path, [Object? body]) => _send('POST', path, body: body ?? const {});
  Future<ApiResponse<dynamic>> patch(String path, [Object? body]) => _send('PATCH', path, body: body ?? const {});
  Future<ApiResponse<dynamic>> put(String path, [Object? body]) => _send('PUT', path, body: body ?? const {});
  Future<ApiResponse<dynamic>> delete(String path, [Object? body]) => _send('DELETE', path, body: body);

  Future<ApiResponse<dynamic>> upload(String path, String filePath, {String field = 'file'}) async {
    final form = FormData.fromMap({field: await MultipartFile.fromFile(filePath)});
    return _send('POST', path, body: form);
  }

  Future<ApiResponse<dynamic>> _send(String method, String path, {Map<String, Object?>? query, Object? body, String? cacheKey, bool retried = false}) async {
    final token = await tokens.idToken(forceRefresh: retried);
    try {
      final res = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: {if (token != null) 'Authorization': 'Bearer $token'}),
      );
      final json = res.data;
      final data = json is Map ? json['data'] : null;
      final meta = json is Map && json['meta'] is Map ? Map<String, dynamic>.from(json['meta'] as Map) : <String, dynamic>{};
      final uid = tokens.currentUserId;
      if (cacheKey != null && uid != null) unawaited(cache.write(uid, cacheKey, {'data': data, 'meta': meta}));
      return ApiResponse<dynamic>(data, meta: meta);
    } on DioException catch (e) {
      final err = mapDioError(e);
      if (err.kind == AppErrorKind.unauthenticated && !retried && token != null) {
        return _send(method, path, query: query, body: body, cacheKey: cacheKey, retried: true);
      }
      if (err.kind == AppErrorKind.unauthenticated) await tokens.onUnauthenticated();
      final uid = tokens.currentUserId;
      if (cacheKey != null && uid != null && (err.kind == AppErrorKind.network || err.kind == AppErrorKind.timeout)) {
        final cached = await cache.read(uid, cacheKey);
        if (cached is Map) {
          return ApiResponse<dynamic>(cached['data'], meta: Map<String, dynamic>.from((cached['meta'] as Map?) ?? const {}), fromCache: true);
        }
      }
      throw err;
    }
  }

  static AppException mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const AppException(AppErrorKind.network);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const AppException(AppErrorKind.timeout);
      default:
        break;
    }
    final status = e.response?.statusCode;
    final body = e.response?.data;
    String? code;
    var fields = const <FieldError>[];
    if (body is Map && body['error'] is Map) {
      final err = body['error'] as Map;
      code = err['code']?.toString();
      final details = err['details'];
      if (details is List) {
        fields = details.whereType<Map<dynamic, dynamic>>().map((d) => FieldError('${d['field']}', '${d['message']}')).toList();
      }
    }
    final kind = switch (code) {
      'UNAUTHENTICATED' => AppErrorKind.unauthenticated,
      'ACCOUNT_RESTRICTED' => AppErrorKind.restricted,
      'PROFILE_REQUIRED' => AppErrorKind.profileRequired,
      'FORBIDDEN' when '${(body as Map)['error']['message']}'.contains('Verify your e-mail') => AppErrorKind.emailNotVerified,
      'FORBIDDEN' => AppErrorKind.forbidden,
      'NOT_FOUND' => AppErrorKind.notFound,
      'VALIDATION_FAILED' => AppErrorKind.validation,
      'CONFLICT' => AppErrorKind.conflict,
      'RATE_LIMITED' => AppErrorKind.rateLimited,
      'PAYLOAD_TOO_LARGE' => AppErrorKind.tooLarge,
      'UNSUPPORTED_MEDIA_TYPE' => AppErrorKind.unsupportedFile,
      _ => status == null ? AppErrorKind.network : (status >= 500 ? AppErrorKind.server : AppErrorKind.unknown),
    };
    return AppException(kind, code: code, fields: fields, statusCode: status);
  }
}
