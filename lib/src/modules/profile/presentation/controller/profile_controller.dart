import 'package:orbital/orbital.dart';

import '../../domain/entities/profile.dart';
import '../../domain/usecases/profile_usecase.dart';

part 'profile_state.dart';

class ProfileController extends OrbitalLifecycle with StateMixin<ProfileState> {
  ProfileController({required this._useCase});

  final ProfileUseCase _useCase;

  @override
  void onInit() {
    emit(const ProfileInitial());
    load();
  }

  Future<void> load() async {
    emit(const ProfileLoading());
    try {
      final data = await _useCase();
      emit(ProfileSuccess(data));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
