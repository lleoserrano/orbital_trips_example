part of 'privacy_controller.dart';

sealed class PrivacyState {
  const PrivacyState();
}

final class PrivacyInitial extends PrivacyState {
  const PrivacyInitial();
}

final class PrivacyLoading extends PrivacyState {
  const PrivacyLoading();
}

final class PrivacySuccess extends PrivacyState {
  const PrivacySuccess(this.settings);

  final PrivacyLogSettings settings;
}

final class PrivacyError extends PrivacyState {
  const PrivacyError(this.message);

  final String message;
}
