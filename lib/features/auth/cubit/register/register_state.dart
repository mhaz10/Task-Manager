part of 'register_cubit.dart';

@immutable
sealed class RegisterState {}

final class RegisterInitialState extends RegisterState {}

final class RegisterLoadingState extends RegisterState {}

final class RegisterSuccessState extends RegisterState {
  final AuthUserModel user;
  // needsVerification = true when email confirmation is enabled in Supabase
  final bool needsVerification;
  RegisterSuccessState(this.user, {this.needsVerification = false});
}

final class RegisterFailureState extends RegisterState {
  final String error;
  RegisterFailureState(this.error);
}
