import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/entities/classroom.dart';
import '../../domain/use_cases/classroom_use_cases.dart';

final class ClassroomListState<T> {
  const ClassroomListState({
    this.items = const [],
    this.loading = false,
    this.loaded = false,
    this.page = -1,
    this.hasMore = false,
    this.failure,
  });
  final List<T> items;
  final bool loading, loaded, hasMore;
  final int page;
  final AppFailure? failure;
}

final class ClassroomListCubit<T> extends Cubit<ClassroomListState<T>> {
  ClassroomListCubit(this._read) : super(ClassroomListState<T>());
  final Future<Result<ClassroomPage<T>>> Function(int) _read;
  Future<void>? _request;

  Future<void> load({bool more = false}) {
    if (isClosed || (more && !state.hasMore)) return Future.value();
    return _request ??= _load(more).whenComplete(() => _request = null);
  }

  Future<void> _load(bool more) async {
    final before = state;
    emit(
      ClassroomListState(
        items: before.items,
        loaded: before.loaded,
        loading: true,
        page: before.page,
        hasMore: before.hasMore,
      ),
    );
    final result = await _read(more ? before.page + 1 : 0);
    if (isClosed) return;
    if (result case Success(:final data)) {
      emit(
        ClassroomListState(
          items: List.unmodifiable([if (more) ...before.items, ...data.items]),
          loaded: true,
          page: data.page,
          hasMore: data.hasMore,
        ),
      );
    } else {
      final failure = result.failureOrNull!;
      final lost =
          failure.cause is ClassroomFailure &&
          (failure.cause! as ClassroomFailure).accessLost;
      emit(
        ClassroomListState(
          items: lost ? [] : before.items,
          loaded: before.loaded,
          page: before.page,
          hasMore: !lost && before.hasMore,
          failure: failure,
        ),
      );
    }
  }
}

final class ClassroomDetailState {
  const ClassroomDetailState({this.course, this.loading = false, this.failure});
  final StudentCourse? course;
  final bool loading;
  final AppFailure? failure;
}

final class ClassroomDetailCubit extends Cubit<ClassroomDetailState> {
  ClassroomDetailCubit(this._useCases, this.id)
    : super(const ClassroomDetailState());
  final ClassroomUseCases _useCases;
  final int id;
  Future<void> load() async {
    if (isClosed || state.loading) return;
    emit(const ClassroomDetailState(loading: true));
    final result = await _useCases.getCourse(id);
    if (!isClosed) {
      emit(
        ClassroomDetailState(
          course: result.dataOrNull,
          failure: result.failureOrNull,
        ),
      );
    }
  }
}

final class MaterialOpenState {
  const MaterialOpenState({this.id, this.failure});
  final int? id;
  final AppFailure? failure;
}

final class MaterialOpenCubit extends Cubit<MaterialOpenState> {
  MaterialOpenCubit(this._useCases) : super(const MaterialOpenState());
  final ClassroomUseCases _useCases;
  final _operation = ClassroomOperation();
  Future<void> open(ClassMaterial material) async {
    if (isClosed || state.id != null) return;
    emit(MaterialOpenState(id: material.id));
    final result = await _useCases.openMaterial(
      material,
      operation: _operation,
    );
    if (!isClosed) emit(MaterialOpenState(failure: result.failureOrNull));
  }

  @override
  Future<void> close() {
    _operation.cancel();
    return super.close();
  }
}
