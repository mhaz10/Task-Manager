import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import '../../data/model/auth_model.dart';
import '../../data/repo/auth_repo.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._authRepo) : super(RegisterInitialState());

  final AuthRepo _authRepo;

  static RegisterCubit get(context) => BlocProvider.of(context);

  void register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(RegisterLoadingState());
    final result = await _authRepo.register(
      name: name,
      email: email,
      password: password,
    );
    result.fold(
      (error) => emit(RegisterFailureState(error)),
      (user) => emit(
        RegisterSuccessState(
          user,
          needsVerification: user.emailVerified == false,
        ),
      ),
    );
  }
}
