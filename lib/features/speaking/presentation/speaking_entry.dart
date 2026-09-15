import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import '../data/storage/speaking_journal_impl.dart';
import '../domain/repositories/speaking_repository.dart';
import 'pages/speaking_page.dart';

final class SpeakingEntry extends StatelessWidget {
  const SpeakingEntry({required this.dependencies, super.key});
  final AppDependencies dependencies;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) {
      if (state is! SessionAuthenticated) return const SizedBox.shrink();
      return SpeakingPage(
        key: ValueKey(state.user.id),
        repository: getIt<SpeakingRepository>(),
        journal: SpeakingJournalImpl(accountId: state.user.id),
        recorder: dependencies.audioRecordingRepository,
        player: dependencies.audioPlaybackRepository,
        permissions: getIt<PermissionRepository>(),
      );
    },
  );
}
