import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../data/model/auth_model.dart';
import '../../data/repo/auth_repo.dart';


part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authRepo) : super(LoginInitialState());

  final AuthRepo _authRepo;

  static LoginCubit get(context) => BlocProvider.of(context);

  void login({required String email, required String password}) async {
    emit(LoginLoadingState());
    final result = await _authRepo.login(email: email, password: password);
    result.fold(
      (error) => emit(LoginFailureState(error)),
      (user)  => emit(LoginSuccessState(user)),
    );
  }
}
