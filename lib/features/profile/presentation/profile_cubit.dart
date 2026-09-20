import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';

final class ProfileState {
  const ProfileState(this.user, {this.failure});
  final AuthenticatedUser user;
  final AppFailure? failure;
}

final class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository, AuthenticatedUser user)
    : super(ProfileState(user));
  final ProfileRepository _repository;
  Future<void>? _loading;
  Future<void> load({bool force = false}) =>
      _loading ??= _load(force).whenComplete(() => _loading = null);
  Future<void> _load(bool force) async {
    await for (final result in _repository.read(force: force)) {
      if (isClosed) return;
      final user = result.dataOrNull;
      if (user != null && user.id != state.user.id) return;
      if ((user == null || user == state.user) &&
          result.failureOrNull == state.failure) {
        continue;
      }
      emit(ProfileState(user ?? state.user, failure: result.failureOrNull));
    }
  }
}
