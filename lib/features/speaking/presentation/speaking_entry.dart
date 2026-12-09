import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';

import '../data/services/mlkit_translation_service.dart';
import '../data/storage/speaking_journal_impl.dart';
import '../data/storage/speaking_recovery_storage.dart';
import '../domain/repositories/custom_scenario_repository.dart';
import '../domain/repositories/speaking_repository.dart';
import 'pages/speaking_page.dart';

final class SpeakingEntry extends StatelessWidget {
  const SpeakingEntry({
    required this.dependencies,
    this.initialScenarioId,
    this.customScenario = false,
    this.initialMine = false,
    this.courseId,
    this.assignmentId,
    this.assignmentCreatedAt,
    this.assignmentSubmitted = false,
    super.key,
  });
  final AppDependencies dependencies;
  final int? initialScenarioId;
  final bool customScenario;
  final bool initialMine;
  final int? courseId, assignmentId;
  final bool assignmentSubmitted;
  final DateTime? assignmentCreatedAt;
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
          courseId,
          assignmentId,
          assignmentSubmitted,
        )),
        initialScenarioId: initialScenarioId,
        assignmentCreatedAt: assignmentCreatedAt,
        customScenario: customScenario,
        initialMine: initialMine,
        onAssignmentCompleted:
            courseId != null && assignmentId != null && !assignmentSubmitted
            ? (resultRefId) async =>
                  (await getIt<MinigameRepository>().submitAssignment(
                    courseId!,
                    assignmentId!,
                    resultRefId,
                  )).fold(
                    onSuccess: (_) => const Result<void>.success(null),
                    onFailure: Result<void>.failure,
                  )
            : null,
        customRepository: getIt<CustomScenarioRepository>(),
        repository: getIt<SpeakingRepository>(),
        journal: SpeakingJournalImpl(
          accountId: state.user.id,
          tokenManager: getIt<TokenManager>(),
          storage: getIt<SpeakingRecoveryStorage>(),
        ),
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
