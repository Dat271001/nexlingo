import 'package:flutter_bloc/flutter_bloc.dart';

final class VocabularyRevision extends Cubit<int> {
  VocabularyRevision() : super(0);

  static final VocabularyRevision shared = VocabularyRevision();

  /// Distinguishes responses started before an account-owner reset.
  int get generation => _generation;
  int _generation = 0;
  String? _accountId;

  void setAccount(String? id) {
    if (id == _accountId) return;
    _accountId = id;
    reset();
  }

  void increment() {
    if (!isClosed) emit(state + 1);
  }

  void reset() {
    _generation++;
    if (!isClosed) emit(0);
  }
}
