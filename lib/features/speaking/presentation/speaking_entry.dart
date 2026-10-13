import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';

import '../data/services/mlkit_translation_service.dart';
import '../data/storage/speaking_journal_impl.dart';
import '../domain/repositories/custom_scenario_repository.dart';
import '../domain/repositories/speaking_repository.dart';
import 'pages/speaking_page.dart';

final class SpeakingEntry extends StatelessWidget {
  const SpeakingEntry({
    required this.dependencies,
    this.initialScenarioId,
    this.customScenario = false,
    this.initialMine = false,
    super.key,
  });
  final AppDependencies dependencies;
  final int? initialScenarioId;
  final bool customScenario;
  final bool initialMine;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) {
      if (state is! SessionAuthenticated) return const SizedBox.shrink();
      return SpeakingPage(
        key: ValueKey((
          state.user.id,
          initialScenarioId,
          customScenario,
          initialMine,
        )),
        initialScenarioId: initialScenarioId,
        customScenario: customScenario,
        initialMine: initialMine,
        customRepository: getIt<CustomScenarioRepository>(),
        repository: getIt<SpeakingRepository>(),
        journal: SpeakingJournalImpl(accountId: state.user.id),
        recorder: dependencies.audioRecordingRepository,
        player: dependencies.audioPlaybackRepository,
        permissions: getIt<PermissionRepository>(),
        createTranslationService: MlKitTranslationService.new,
        studentName: state.user.fullName,
        studentAvatarUrl: state.user.avatarUrl,
      );
    },
  );
}

final class CustomScenariosEntry extends StatelessWidget {
  const CustomScenariosEntry({required this.builder, super.key});
  final Widget Function(CustomScenarioRepository) builder;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) => state is! SessionAuthenticated
        ? const SizedBox.shrink()
        : KeyedSubtree(
            key: ValueKey(state.user.id),
            child: builder(getIt<CustomScenarioRepository>()),
          ),
  );
}

final class SpeakingReportsEntry extends StatelessWidget {
  const SpeakingReportsEntry({required this.builder, super.key});
  final Widget Function(SpeakingRepository repository) builder;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) => state is! SessionAuthenticated
        ? const SizedBox.shrink()
        : KeyedSubtree(
            key: ValueKey(state.user.id),
            child: builder(getIt<SpeakingRepository>()),
          ),
  );
}
