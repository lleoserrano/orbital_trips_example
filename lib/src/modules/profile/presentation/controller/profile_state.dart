part of 'profile_controller.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileSuccess extends ProfileState {
  const ProfileSuccess(this.data);

  final Profile data;
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;
}
