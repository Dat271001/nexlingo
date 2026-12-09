import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/pronunciation/domain/use_cases/resolve_assigned_example.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class _AssignedExampleCubit extends Cubit<Result<int>?> {
  _AssignedExampleCubit(this.resolve, this.id) : super(null);
  final ResolveAssignedExample resolve;
  final int id;
  bool loading = false;
  Future<void> load() async {
    if (loading || isClosed) return;
    loading = true;
    emit(null);
    final result = await resolve(id, isCurrent: () => !isClosed);
    loading = false;
    if (!isClosed) emit(result);
  }
}

final class IpaAssignmentEntry extends StatefulWidget {
  const IpaAssignmentEntry({
    required this.resolve,
    required this.exampleId,
    required this.builder,
    super.key,
  });
  final ResolveAssignedExample resolve;
  final int exampleId;
  final Widget Function(int phonemeId) builder;
  @override
  State<IpaAssignmentEntry> createState() => _IpaAssignmentEntryState();
}

final class _IpaAssignmentEntryState extends State<IpaAssignmentEntry> {
  late final cubit = _AssignedExampleCubit(widget.resolve, widget.exampleId)
    ..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<_AssignedExampleCubit, Result<int>?>(
        bloc: cubit,
        builder: (context, state) {
          if (state?.dataOrNull case final int id) return widget.builder(id);
          return Scaffold(
            appBar: nexLingoAppBar(
              context,
              title: Text(context.l10n.ipaPracticeTitle),
            ),
            body: AppErrorFeedback(
              message: state?.isFailure == true
                  ? context.l10n.ipaPracticeTargetUnavailableMessage
                  : null,
              errorIdentity: state?.failureOrNull,
              child: state == null
                  ? const NexLingoSkeleton(rows: 3)
                  : Center(
                      child: TextButton.icon(
                        onPressed: cubit.load,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.vocabRetry),
                      ),
                    ),
            ),
          );
        },
      );
}
