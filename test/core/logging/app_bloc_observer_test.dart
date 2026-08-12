import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/logging/app_bloc_observer.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

void main() {
  test('AppBlocObserver logs metadata without event payloads', () {
    final logger = _RecordingLogger();
    final observer = AppBlocObserver(logger);
    final bloc = _SensitiveBloc();

    observer.onEvent(bloc, const _SensitiveSubmitted('secret-password'));
    observer.onTransition(
      bloc,
      const Transition<_SensitiveSubmitted, int>(
        currentState: 0,
        event: _SensitiveSubmitted('secret-password'),
        nextState: 1,
      ),
    );

    expect(logger.debugMessages.join('\n'), contains('_SensitiveSubmitted'));
    expect(logger.debugMessages.join('\n'), isNot(contains('secret-password')));
  });

  test(
    'AppBlocObserver records error type without sensitive event payloads',
    () {
      final logger = _RecordingLogger();
      final observer = AppBlocObserver(logger);
      final bloc = _SensitiveBloc();

      observer.onError(bloc, StateError('secret-password'), StackTrace.current);

      expect(logger.errorMessages.single, contains('StateError'));
      expect(logger.errorMessages.single, isNot(contains('secret-password')));
      expect(logger.lastError.toString(), isNot(contains('secret-password')));
    },
  );
}

final class _SensitiveSubmitted {
  const _SensitiveSubmitted(this.password);

  final String password;

  @override
  String toString() => '_SensitiveSubmitted(password: $password)';
}

final class _SensitiveBloc extends Bloc<_SensitiveSubmitted, int> {
  _SensitiveBloc() : super(0) {
    on<_SensitiveSubmitted>((event, emit) => emit(state + 1));
  }
}

final class _RecordingLogger implements AppLogger {
  final List<String> debugMessages = <String>[];
  final List<String> errorMessages = <String>[];
  Object? lastError;

  @override
  void debug(String message) {
    debugMessages.add(message);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    errorMessages.add(message);
    lastError = error;
  }

  @override
  void info(String message) {}

  @override
  void warning(String message) {}
}
