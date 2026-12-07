import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_cubit.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

import 'widgets/profile_destinations.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_learning_overview.dart';

final class ProfilePage extends StatefulWidget {
  const ProfilePage({
    this.repository,
    this.learningRepository,
    this.onPlacementRequired,
    super.key,
  });
  final ProfileRepository? repository;
  final LearningProgressRepository? learningRepository;
  final VoidCallback? onPlacementRequired;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

final class _ProfilePageState extends State<ProfilePage> {
  ProfileCubit? _cubit;
  LearningProgressCubit? _learningCubit;
  StreamSubscription<ProfileState>? _subscription;
  @override
  void initState() {
    super.initState();
    final session = context.read<SessionBloc>();
    final state = session.state;
    final repository = widget.repository;
    if (repository != null && state is SessionAuthenticated) {
      _cubit = ProfileCubit(repository, state.user);
      _subscription = _cubit!.stream.listen((value) {
        if (mounted && !session.isClosed) {
          session.add(SessionUserUpdated(value.user));
        }
      });
    }
    if (widget.learningRepository case final repository?) {
      if (state is SessionAuthenticated) {
        _learningCubit = LearningProgressCubit(repository);
      }
    }
    unawaited(_refresh());
  }

  Future<void> _refresh({bool force = false}) async {
    await Future.wait<void>([
      if (_cubit case final cubit?) cubit.load(force: force),
      if (_learningCubit case final cubit?) ...[
        cubit.loadProfile(),
        cubit.loadSummary(),
      ],
    ]);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_cubit?.close());
    unawaited(_learningCubit?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StatusBarRegion(
    backgroundColor: Theme.of(context).colorScheme.surface,
    navigationBarIconBrightness: Theme.of(context).brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark,
    child: _buildContent(context),
  );

  Widget _buildContent(BuildContext context) => VocabularyRouteScope(
    onReturn: _refresh,
    onResume: _refresh,
    child: _cubit == null
        ? _content(context)
        : BlocBuilder<ProfileCubit, ProfileState>(
            bloc: _cubit,
            builder: (context, state) => AppErrorFeedback(
              message: state.failure == null
                  ? null
                  : context.l10n.vocabLoadError,
              errorIdentity: state.failure,
              child: _content(context),
            ),
          ),
  );

  Widget _content(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ContentConstraints.formMaxWidth,
                ),
                child: const ProfileToolbar(key: Key('profileHeader')),
              ),
            ),
            Expanded(
              child: BlocBuilder<SessionBloc, SessionState>(
                builder: (context, state) {
                  final user = state is SessionAuthenticated
                      ? state.user
                      : null;
                  final name = user?.fullName.trim() ?? '';
                  final email = user?.email.trim() ?? '';
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.formMaxWidth,
                      ),
                      child: LayoutBuilder(
                        builder: (context, bounds) => Column(
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: bounds.maxHeight * .64,
                              ),
                              child: SingleChildScrollView(
                                primary: false,
                                physics: const ClampingScrollPhysics(),
                                child: ProfileHeader(
                                  name: name,
                                  email: email,
                                  avatarUrl: user?.avatarUrl,
                                ),
                              ),
                            ),
                            Expanded(
                              child: NexLingoRefreshIndicator(
                                onRefresh: () => _refresh(force: true),
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.paddingOf(
                                      context,
                                    ).bottom,
                                  ),
                                  children: [
                                    if (_learningCubit case final cubit?) ...[
                                      const SizedBox(height: AppSpacing.space3),
                                      BlocBuilder<
                                        LearningProgressCubit,
                                        LearningProgressState
                                      >(
                                        bloc: cubit,
                                        builder: (context, learning) => Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.space5,
                                          ),
                                          child: ProfileLearningOverview(
                                            state: learning,
                                            onRetry: () =>
                                                _refresh(force: true),
                                            onPlacementRequired:
                                                widget.onPlacementRequired,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        0,
                                      ),
                                      child: ProfileLeaderboardCard(),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        20,
                                      ),
                                      child: ProfileRoadmapCard(),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        24,
                                      ),
                                      child: ProfilePremiumCard(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
