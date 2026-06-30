import 'package:dartz/dartz.dart';
import '../model/auth_model.dart';

abstract class AuthRepo {
  Future<Either<String, AuthUserModel>> login({
    required String email,
    required String password,
  });

  Future<Either<String, AuthUserModel>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<String, void>> logout();
}
