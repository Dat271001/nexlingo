import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';

final class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger);

  final AppLogger _logger;

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    _logger.debug('Bloc event ${bloc.runtimeType}.${event.runtimeType}');
    super.onEvent(bloc, event);
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    _logger.debug(
      'Bloc transition ${bloc.runtimeType}: '
      '${transition.currentState.runtimeType} -> '
      '${transition.nextState.runtimeType}',
    );
    super.onTransition(bloc, transition);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    CrashReporting.instance.record(error, stackTrace, origin: CrashOrigin.bloc);
    _logger.error(
      'Bloc error ${bloc.runtimeType}: ${error.runtimeType}',
      error: error.runtimeType,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
