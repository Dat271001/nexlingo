import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/translation_service.dart';
import 'speaking_cleanup.dart';

typedef SpeakingTranslationKey = ({int sessionId, int turnId, String text});

final class SpeakingTranslationState {
  const SpeakingTranslationState({
    this.loading = false,
    this.expanded = false,
    this.failed = false,
    this.text,
  });
  final bool loading, expanded, failed;
  final String? text;
}

final class SpeakingTranslationCubit
    extends Cubit<Map<SpeakingTranslationKey, SpeakingTranslationState>> {
  SpeakingTranslationCubit(this._service) : super(const {});
  final TranslationService? _service;
  int _generation = 0;

  Future<void> prepare() async {
    final service = _service;
    if (service case final PreparedTranslationService prepared) {
      await speakingCleanup(prepared.prepare);
    }
  }

  void clear() {
    _generation++;
    if (!isClosed) emit(const {});
  }

  Future<void> toggle(SpeakingTranslationKey key) async {
    if (isClosed || key.text.trim().isEmpty) return;
    final previous = state[key];
    if (previous?.loading == true) return;
    if (previous?.text != null) {
      _set(
        key,
        SpeakingTranslationState(
          text: previous!.text,
          expanded: !previous.expanded,
        ),
      );
      return;
    }
    _set(key, const SpeakingTranslationState(loading: true, expanded: true));
    final generation = _generation;
    final result = await _service?.translateEnglishToVietnamese(key.text);
    if (isClosed || generation != _generation) return;
    _set(
      key,
      SpeakingTranslationState(
        text: result?.dataOrNull,
        expanded: true,
        failed: result == null || result.isFailure,
      ),
    );
  }

  void _set(SpeakingTranslationKey key, SpeakingTranslationState value) {
    final updated = {...state, key: value};
    if (updated.length > 240) updated.remove(updated.keys.first);
    emit(Map.unmodifiable(updated));
  }

  @override
  Future<void> close() {
    if (_service != null) unawaited(speakingCleanup(_service.close));
    return super.close();
  }
}
