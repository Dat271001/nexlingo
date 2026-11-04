import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';

final class PersonalInformationState {
  const PersonalInformationState(
    this.user, {
    this.loading = false,
    this.loaded = false,
    this.saving = false,
    this.saved = false,
    this.failure,
    this.avatar,
    this.selecting = false,
  });
  final AuthenticatedUser user;
  final bool loading, loaded, saving, saved;
  final AppFailure? failure;
  final ProfileAvatar? avatar;
  final bool selecting;
  bool get busy => saving || selecting;
}

final class PersonalInformationCubit extends Cubit<PersonalInformationState> {
  PersonalInformationCubit(this._repository, AuthenticatedUser user)
    : super(PersonalInformationState(user));
  final ProfileRepository _repository;

  Future<void> load() async {
    if (state.loading || state.busy) return;
    emit(PersonalInformationState(state.user, loading: true));
    await for (final result in _repository.read(force: true)) {
      if (isClosed) return;
      final user = result.dataOrNull;
      if (user != null && user.id != state.user.id) continue;
      emit(
        PersonalInformationState(
          user ?? state.user,
          loaded: user != null,
          failure: result.failureOrNull,
        ),
      );
    }
    if (!isClosed && state.loading) emit(PersonalInformationState(state.user));
  }

  Future<void> save(String name, String phone) async {
    if (!state.loaded || state.busy || name.trim().isEmpty) return;
    final user = state.user;
    final avatar = state.avatar;
    emit(
      PersonalInformationState(
        user,
        loaded: true,
        saving: true,
        avatar: avatar,
      ),
    );
    final result = await _repository.update(
      current: user,
      fullName: name,
      phone: phone,
      avatar: avatar,
    );
    if (isClosed) return;
    final updated = result.dataOrNull;
    if (updated != null && updated.id != user.id) {
      emit(PersonalInformationState(user));
      return;
    }
    emit(
      PersonalInformationState(
        updated ?? user,
        loaded: true,
        saved: updated != null,
        failure: result.failureOrNull,
        avatar: updated == null ? avatar : null,
      ),
    );
  }

  Future<void> chooseAvatar() async {
    if (!state.loaded || state.busy) return;
    final previous = state;
    emit(
      PersonalInformationState(
        previous.user,
        loaded: true,
        selecting: true,
        avatar: previous.avatar,
      ),
    );
    final result = await _repository.chooseAvatar();
    if (isClosed) return;
    emit(
      PersonalInformationState(
        previous.user,
        loaded: true,
        avatar: result.dataOrNull ?? previous.avatar,
        failure: result.failureOrNull,
      ),
    );
  }

  void discardAvatar() {
    if (!state.busy) {
      emit(PersonalInformationState(state.user, loaded: state.loaded));
    }
  }
}
