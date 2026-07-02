import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/core/network/api_cache.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class _CurlInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final StringBuffer curl = StringBuffer('curl -X ${options.method}');

    // Headers (Dio merges _dio.options.headers into options.headers before interceptors run,
    // so uid and content-type are both present here)
    options.headers.forEach((k, v) {
      curl.write(" \\\n  -H '$k: $v'");
    });

    // Body — handle FormData vs JSON differently
    final data = options.data;
    if (data != null) {
      if (data is FormData) {
        // FormData contains files, can't be serialized for curl
        curl.write(
            " \\\n  # FormData with ${data.files.length} file(s) and ${data.fields.length} field(s)");
      } else {
        final body = data is String ? data : jsonEncode(data);
        curl.write(" \\\n  -d '$body'");
      }
    }

    // URL (base + path + query)
    final uri = options.uri;
    curl.write(" \\\n  '${uri.toString()}'");

    log('╔══ cURL ══════════════════════════════════════\n${curl.toString()}\n╚═══════════════════════════════════════════════',
        name: 'DioClient');

    handler.next(options);
  }
}

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio();

    _dio
      ..options.baseUrl = Config.baseUrl
      ..options.headers = {
        HttpHeaders.contentTypeHeader: ContentType.json.mimeType,
        'uid': ''
      }
      ..options.connectTimeout = const Duration(milliseconds: 45000)
      ..options.receiveTimeout = const Duration(milliseconds: 45000)
      ..options.responseType = ResponseType.json
      ..interceptors.add(_CurlInterceptor())
      ..interceptors.add(PrettyDioLogger(
          compact: false,
          requestBody: true,
          logPrint: (object) => log(object.toString())));
  }

  /// Maps DioException to a readable message so "Exception: DioException [...]"
  /// never surfaces to the user.
  Exception _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
            "Connection timed out. Please check your internet and try again.");
      case DioExceptionType.connectionError:
        return Exception("No internet connection. Please check your network.");
      case DioExceptionType.badResponse:
        if (e.response?.data != null && e.response!.data is Map) {
          final map = e.response!.data as Map;
          if (map.containsKey("ResponseMsg") && map["ResponseMsg"] != null) {
            return Exception(map["ResponseMsg"].toString());
          }
        }
        final code = e.response?.statusCode;
        return Exception("Server error ($code). Please try again later.");
      default:
        return Exception("Something went wrong. Please try again.");
    }
  }

  /// * GET
  Future<Response<dynamic>> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var uid = preferences.uid;
      if (uid.isNotEmpty) {
        _dio.options.headers['uid'] = uid;
      }
      final response = await _dio.get(url,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
          onReceiveProgress: onReceiveProgress);
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// * POST
  Future<Response<dynamic>> post(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var uid = preferences.uid;
      if (uid.isNotEmpty) {
        _dio.options.headers['uid'] = uid;
      }
      final response = await _dio.post(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// * PUT
  Future<Response<dynamic>> put(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var uid = preferences.uid;
      if (uid.isNotEmpty) {
        _dio.options.headers['uid'] = uid;
      }
      final response = await _dio.put(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// * PATCH
  Future<Response<dynamic>> patch(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var uid = preferences.uid;
      if (uid.isNotEmpty) {
        _dio.options.headers['uid'] = uid;
      }
      final response = await _dio.patch(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// SWR (Stale-While-Revalidate) POST.
  /// Emits up to twice:
  ///   1st — cached data (instant, if available and not force-refreshed)
  ///   2nd — fresh API response (only if different from what was cached)
  Stream<Map<String, dynamic>> swrPost(
    String url, {
    Map<String, dynamic>? data,
    bool forceRefresh = false,
  }) async* {
    final endpoint = Uri.parse(url).path;

    if (!forceRefresh) {
      // 1. Try to fetch a fresh cache (within TTL)
      final fresh = await ApiCache.get(endpoint, data, ignoreExpiry: false);
      if (fresh != null) {
        yield fresh;
        return; // Cache is fresh, exit early without unnecessary network call
      }

      // 2. If cache is stale, yield it as placeholder while revalidating
      final stale = await ApiCache.get(endpoint, data, ignoreExpiry: true);
      if (stale != null) {
        yield stale;
      }
    }

    try {
      final response = await post(url, data: data);
      if (response.statusCode == 200) {
        final fresh = Map<String, dynamic>.from(response.data as Map);
        final prev = await ApiCache.get(endpoint, data, ignoreExpiry: true);
        await ApiCache.set(endpoint, data, fresh);
        if (forceRefresh || prev == null || jsonEncode(fresh) != jsonEncode(prev)) {
          yield fresh;
        }
      }
    } on Exception {
      if (!forceRefresh) {
        // Already emitted cache above — swallow network error silently.
        return;
      }
      rethrow;
    }
  }

  /// * DELETE
  Future<dynamic> delete(
    String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var uid = preferences.uid;
      if (uid.isNotEmpty) {
        _dio.options.headers['uid'] = uid;
      }
      final response = await _dio.delete(uri,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken);
      return response;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }
}
