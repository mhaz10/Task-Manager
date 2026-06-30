import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../cache/cache_helper.dart';
import '../cache/cache_data.dart';
import '../cache/cache_keys.dart';
import 'api_response.dart';
import 'end_points.dart';

class ApiHelper {
  // ── Singleton ───────────────────────────────────────────────
  static final ApiHelper _instance = ApiHelper._init();
  factory ApiHelper() {
    _instance._initDio();
    return _instance;
  }
  ApiHelper._init();

  /// Set this from the app's root widget so ApiHelper can react to an
  /// expired/invalid session (e.g. navigate back to the login screen)
  /// without needing a BuildContext of its own.
  static VoidCallback? onSessionExpired;

  // ── Dio Instance ────────────────────────────────────────────
  // Supabase REST uses /rest/v1/ as base
  // Auth endpoints use full URL (defined in EndPoints)
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: EndPoints.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        // Required by Supabase on every request
        'apikey': EndPoints.supabaseAnonKey,
        'Content-Type': 'application/json',
        // Tell Supabase to return the inserted/updated row
        'Prefer': 'return=representation',
      },
    ),
  );

  bool _dioInitialized = false;
  // Avoids firing multiple parallel refresh-token calls when several
  // requests fail with 401 at the same time.
  Future<bool>? _refreshing;

  void _initDio() {
    if (_dioInitialized) return;
    _dioInitialized = true;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            debugPrint('--- Endpoint : ${options.method} ${options.path}');
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (kDebugMode) {
            debugPrint('--- Error : ${error.response?.statusCode} ${error.response?.data}');
          }

          final bool isUnauthorized = error.response?.statusCode == 401;
          final bool isAuthEndpoint = error.requestOptions.path.contains('/auth/v1/');

          // Try a one-shot token refresh + retry for protected, non-auth
          // requests whose access token has expired.
          if (isUnauthorized && !isAuthEndpoint) {
            final refreshed = await _refreshAccessToken();
            if (refreshed) {
              try {
                final retryOptions = error.requestOptions;
                retryOptions.headers['Authorization'] = 'Bearer ${CacheData.accessToken}';
                final retryResponse = await dio.fetch(retryOptions);
                return handler.resolve(retryResponse);
              } catch (_) {
                // fall through to session-expired handling below
              }
            }
            await _clearSession();
            onSessionExpired?.call();
          }

          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshAccessToken() {
    // De-duplicate concurrent refresh attempts.
    return _refreshing ??= () async {
      try {
        final refreshToken = CacheHelper.getData(key: CacheKeys.refreshToken) as String?;
        if (refreshToken == null || refreshToken.isEmpty) return false;

        final response = await dio.post(
          EndPoints.refreshToken,
          data: {'refresh_token': refreshToken},
          options: Options(headers: {'apikey': EndPoints.supabaseAnonKey}),
        );

        final data = response.data;
        if (data is Map && data['access_token'] != null) {
          final newAccessToken = data['access_token'] as String;
          final newRefreshToken = data['refresh_token'] as String?;

          CacheData.accessToken = newAccessToken;
          await CacheHelper.saveData(key: CacheKeys.accessToken, value: newAccessToken);
          await CacheHelper.saveData(key: CacheKeys.refreshToken, value: newRefreshToken);
          return true;
        }
        return false;
      } catch (_) {
        return false;
      } finally {
        _refreshing = null;
      }
    }();
  }

  Future<void> _clearSession() async {
    CacheData.accessToken = null;
    CacheData.userId = null;
    CacheData.userName = null;
    await CacheHelper.removeData(key: CacheKeys.accessToken);
    await CacheHelper.removeData(key: CacheKeys.refreshToken);
    await CacheHelper.removeData(key: CacheKeys.userId);
    await CacheHelper.removeData(key: CacheKeys.userName);
  }

  // ── Base Headers ────────────────────────────────────────────
  Map<String, dynamic> _buildHeaders({
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) {
    return {
      'apikey': EndPoints.supabaseAnonKey,
      if (isProtected) 'Authorization': 'Bearer ${CacheData.accessToken}',
      if (extraHeaders != null) ...extraHeaders,
    };
  }

  // ── POST ────────────────────────────────────────────────────
  Future<ApiResponse> postRequest({
    required String endPoint,
    Map<String, dynamic>? data,
    bool isFormData = false,       // Supabase REST uses JSON not FormData
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final response = await dio.post(
        endPoint,
        data: isFormData ? FormData.fromMap(data ?? {}) : (data ?? {}),
        options: Options(
          headers: _buildHeaders(
            isProtected: isProtected,
            extraHeaders: extraHeaders,
          ),
        ),
      );
      return ApiResponse.fromResponse(response);
    } catch (e) {
      return ApiResponse.fromError(e);
    }
  }

  // ── GET ─────────────────────────────────────────────────────
  // Supabase filtering uses query params: ?id=eq.UUID&status=eq.active
  Future<ApiResponse> getRequest({
    required String endPoint,
    Map<String, dynamic>? queryParams,   // Supabase filters go here
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final response = await dio.get(
        endPoint,
        queryParameters: queryParams,
        options: Options(
          headers: _buildHeaders(
            isProtected: isProtected,
            extraHeaders: extraHeaders,
          ),
        ),
      );
      return ApiResponse.fromResponse(response);
    } catch (e) {
      return ApiResponse.fromError(e);
    }
  }

  // ── PATCH (Supabase uses PATCH not PUT for partial updates) ─
  Future<ApiResponse> patchRequest({
    required String endPoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,   // filters: ?id=eq.UUID
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final response = await dio.patch(
        endPoint,
        data: data ?? {},
        queryParameters: queryParams,
        options: Options(
          headers: _buildHeaders(
            isProtected: isProtected,
            extraHeaders: extraHeaders,
          ),
        ),
      );
      return ApiResponse.fromResponse(response);
    } catch (e) {
      return ApiResponse.fromError(e);
    }
  }

  // ── PUT ─────────────────────────────────────────────────────
  Future<ApiResponse> putRequest({
    required String endPoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final response = await dio.put(
        endPoint,
        data: data ?? {},
        queryParameters: queryParams,
        options: Options(
          headers: _buildHeaders(
            isProtected: isProtected,
            extraHeaders: extraHeaders,
          ),
        ),
      );
      return ApiResponse.fromResponse(response);
    } catch (e) {
      return ApiResponse.fromError(e);
    }
  }

  // ── DELETE ──────────────────────────────────────────────────
  Future<ApiResponse> deleteRequest({
    required String endPoint,
    Map<String, dynamic>? queryParams,   // filters: ?id=eq.UUID
    bool isProtected = false,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final response = await dio.delete(
        endPoint,
        queryParameters: queryParams,
        options: Options(
          headers: _buildHeaders(
            isProtected: isProtected,
            extraHeaders: extraHeaders,
          ),
        ),
      );
      return ApiResponse.fromResponse(response);
    } catch (e) {
      return ApiResponse.fromError(e);
    }
  }
}
