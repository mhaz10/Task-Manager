import 'package:dartz/dartz.dart';
import 'package:task_manager/core/network/end_points.dart';
import '../../../../core/cache/cache_helper.dart';
import '../../../../core/cache/cache_data.dart';
import '../../../../core/cache/cache_keys.dart';
import '../../../../core/network/api_helper.dart';
import '../../../../core/network/api_response.dart';

import '../model/auth_model.dart';
import 'auth_repo.dart';

class AuthRepoImplementation implements AuthRepo {
  // singleton
  AuthRepoImplementation._internal();
  static final AuthRepoImplementation _repo = AuthRepoImplementation._internal();
  factory AuthRepoImplementation() => _repo;

  final ApiHelper _apiHelper = ApiHelper();

  /// Persists the session (tokens + basic profile info) both to disk
  /// (SharedPreferences, via CacheHelper) and to the in-memory CacheData
  /// used for quick, synchronous reads (e.g. building headers, routing).
  Future<void> _persistSession(AuthModel authModel) async {
    CacheData.accessToken = authModel.accessToken;
    CacheData.userId = authModel.user?.id;
    CacheData.userName = authModel.user?.name;

    await CacheHelper.saveData(key: CacheKeys.accessToken, value: authModel.accessToken);
    await CacheHelper.saveData(key: CacheKeys.refreshToken, value: authModel.refreshToken);
    await CacheHelper.saveData(key: CacheKeys.userName, value: authModel.user?.name);
    await CacheHelper.saveData(key: CacheKeys.userId, value: authModel.user?.id);
  }

  // ── Login ────────────────────────────────────────────────────
  @override
  Future<Either<String, AuthUserModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final ApiResponse response = await _apiHelper.postRequest(
        endPoint: EndPoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (!response.status) {
        return Left(response.message);
      }

      if (response.data is! Map<String, dynamic>) {
        return const Left('Unexpected response from server.');
      }

      final authModel = AuthModel.fromJson(response.data as Map<String, dynamic>);

      if (authModel.accessToken == null || authModel.user == null) {
        return const Left('Login failed, please try again.');
      }

      await _persistSession(authModel);
      return Right(authModel.user!);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Register ─────────────────────────────────────────────────
  @override
  Future<Either<String, AuthUserModel>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final ApiResponse response = await _apiHelper.postRequest(
        endPoint: EndPoints.register,
        data: {
          'email': email,
          'password': password,
          'data': {'name': name},
        },
      );

      if (!response.status) {
        return Left(response.message);
      }

      if (response.data is! Map<String, dynamic>) {
        return const Left('Unexpected response from server.');
      }

      final authModel = AuthModel.fromJson(response.data as Map<String, dynamic>);

      if (authModel.user == null) {
        return const Left('Registration failed, please try again.');
      }

      // Tokens are only present in the response if Supabase email
      // confirmation is disabled for the project. If confirmation is
      // required, accessToken is null and the user must verify by email
      // before they can log in - we still treat the *registration* as
      // successful, the UI decides what to show based on `needsVerification`.
      if (authModel.accessToken != null) {
        await _persistSession(authModel);
      }

      return Right(authModel.user!);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Logout ───────────────────────────────────────────────────
  @override
  Future<Either<String, void>> logout() async {
    try {
      // Best-effort call to invalidate the refresh token server-side.
      // Even if this fails (e.g. no internet), we still clear the local
      // session below so the user is logged out of the app.
      await _apiHelper.postRequest(
        endPoint: EndPoints.logout,
        isProtected: true,
      );
    } catch (_) {
      // ignored on purpose - local logout still proceeds
    }

    CacheData.accessToken = null;
    CacheData.userId = null;
    CacheData.userName = null;
    await CacheHelper.removeData(key: CacheKeys.accessToken);
    await CacheHelper.removeData(key: CacheKeys.refreshToken);
    await CacheHelper.removeData(key: CacheKeys.userId);
    await CacheHelper.removeData(key: CacheKeys.userName);

    return const Right(null);
  }
}
