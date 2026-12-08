import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import '../../domain/entities/custom_scenario.dart';
import '../../domain/repositories/custom_scenario_repository.dart';
import '../../domain/repositories/speaking_repository.dart';
import 'speaking_performance.dart';

final class CustomScenarioState {
  const CustomScenarioState({
    this.items = const [],
    this.page = -1,
    this.hasMore = true,
    this.loading = false,
    this.failure,
  });
  final List<CustomScenario> items;
  final int page;
  final bool hasMore, loading;
  final AppFailure? failure;
}

final class CustomScenarioCubit extends Cubit<CustomScenarioState> {
  CustomScenarioCubit(CustomScenarioRepository repository)
    : _repository = repository.scoped(),
      super(const CustomScenarioState());
  final CustomScenarioRepository _repository;
  Future<void> loadCatalog({bool more = false}) async {
    if (state.loading || isClosed || (more && !state.hasMore)) return;
    final previous = state;
    final items = <int, CustomScenario>{
      if (more)
        for (final item in previous.items) item.id: item,
    };
    var page = more ? previous.page + 1 : 0;
    var lastPage = more ? previous.page : -1;
    var hasMore = true;
    AppFailure? failure;

    emit(
      CustomScenarioState(
        items: previous.items,
        page: more ? previous.page : -1,
        hasMore: more ? previous.hasMore : true,
        loading: true,
      ),
    );

    while (true) {
      final result = await _repository.list(page: page);
      if (isClosed || isSpeakingCancellation(result.failureOrNull)) return;
      if (result.isFailure) {
        failure = result.failureOrNull;
        hasMore = true;
        break;
      }
      final data = result.dataOrNull!;
      for (final item in data.items) {
        items[item.id] = item;
      }
      lastPage = data.currentPage;
      hasMore = data.hasMore;
      if (!hasMore) break;
      page = data.currentPage + 1;
    }

    emit(
      CustomScenarioState(
        items: List.unmodifiable(items.values),
        page: lastPage,
        hasMore: hasMore,
        failure: failure,
      ),
    );
  }

  Future<void> load({bool more = false}) async {
    if (state.loading || (more && !state.hasMore)) return;
    final page = more ? state.page + 1 : 0;
    emit(
      CustomScenarioState(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
        loading: true,
      ),
    );
    final result = await _repository.list(page: page);
    if (isClosed || isSpeakingCancellation(result.failureOrNull)) return;
    final data = result.dataOrNull;
    final items = <int, CustomScenario>{
      if (more)
        for (final item in state.items) item.id: item,
      if (data != null)
        for (final item in data.items) item.id: item,
    };
    emit(
      CustomScenarioState(
        items: data == null ? state.items : List.unmodifiable(items.values),
        page: data?.currentPage ?? state.page,
        hasMore: data?.hasMore ?? state.hasMore,
        failure: result.failureOrNull,
      ),
    );
  }

  @override
  Future<void> close() {
    _repository.cancel();
    return super.close();
  }
}

final class ScenarioEditorState {
  const ScenarioEditorState({
    this.scenario,
    this.loading = false,
    this.saving = false,
    this.suggesting = false,
    this.deleting = false,
    this.suggestion,
    this.profileLoading = false,
    this.failure,
  });
  final CustomScenario? scenario;
  final bool loading, saving, suggesting, deleting;
  final ScenarioSuggestion? suggestion;
  final bool profileLoading;
  final AppFailure? failure;
  bool get busy =>
      loading || saving || suggesting || deleting || profileLoading;
}

final class ScenarioEditorCubit extends Cubit<ScenarioEditorState> {
  ScenarioEditorCubit(
    CustomScenarioRepository repository, {
    this.profileRepository,
    CustomScenario? initialScenario,
  }) : _repository = repository.scoped(),
       super(ScenarioEditorState(scenario: initialScenario));
  final CustomScenarioRepository _repository;
  final AdaptiveLearningRepository? profileRepository;
  String? _profileLevel;
  void acceptSaved(CustomScenario scenario) {
    if (!isClosed && !state.busy) _emit(scenario: scenario);
  }

  void _emit({
    CustomScenario? scenario,
    bool loading = false,
    bool saving = false,
    bool suggesting = false,
    bool deleting = false,
    ScenarioSuggestion? suggestion,
    bool profileLoading = false,
    AppFailure? failure,
    bool clearSuggestion = false,
  }) {
    if (isClosed) return;
    emit(
      ScenarioEditorState(
        scenario: scenario ?? state.scenario,
        loading: loading,
        saving: saving,
        suggesting: suggesting,
        deleting: deleting,
        suggestion: clearSuggestion ? null : suggestion ?? state.suggestion,
        profileLoading: profileLoading,
        failure: failure,
      ),
    );
  }

  Future<void> load(int id) async {
    if (state.busy) return;
    _emit(loading: true);
    final result = await _repository.detail(id);
    if (!isClosed) {
      _emit(scenario: result.dataOrNull, failure: result.failureOrNull);
    }
  }

  Future<String?> profileLevel() async {
    if (_profileLevel != null) return _profileLevel;
    if (state.busy || profileRepository == null) return null;
    _emit(profileLoading: true);
    final result = await profileRepository!.getLearnerProfile();
    if (isClosed) return null;
    final level = result.dataOrNull?.cefr;
    if (ScenarioDraft.levels.contains(level)) _profileLevel = level;
    _emit(failure: result.failureOrNull);
    return _profileLevel;
  }

  Future<CustomScenario?> save(ScenarioDraft draft, {int? id}) async {
    if (state.busy || draft.invalidFields.isNotEmpty) return null;
    _emit(saving: true);
    final performance = SpeakingPerformance('scenario_save');
    final result = await _repository.save(draft, id: id);
    performance.mark(result.isSuccess ? 'usable' : 'failed');
    if (isClosed) return null;
    _emit(scenario: result.dataOrNull, failure: result.failureOrNull);
    return result.dataOrNull;
  }

  Future<void> suggest(String description, ScenarioDraft draft) async {
    if (state.busy) return;
    _emit(suggesting: true);
    final performance = SpeakingPerformance('scenario_generate');
    final result = await _repository.suggest(description, draft);
    performance.mark(result.isSuccess ? 'returned' : 'failed');
    if (isClosed) return;
    _emit(suggestion: result.dataOrNull, failure: result.failureOrNull);
  }

  Future<bool> delete(int id) async {
    if (state.busy) return false;
    _emit(deleting: true);
    final result = await _repository.delete(id);
    if (isClosed) return false;
    _emit(failure: result.failureOrNull);
    return result.isSuccess;
  }

  void clearSuggestion() => _emit(clearSuggestion: true);
  @override
  Future<void> close() {
    _repository.cancel();
    return super.close();
  }
}
