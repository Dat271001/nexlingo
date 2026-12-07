import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/tutor.dart';
import '../bloc/tutor_chat_cubit.dart';
import 'tutor_message.dart';
import 'tutor_prompts.dart';
import 'tutor_states.dart';

class TutorTimeline extends StatefulWidget {
  const TutorTimeline({required this.cubit, required this.onPrompt, super.key});
  final TutorChatCubit cubit;
  final ValueChanged<String> onPrompt;
  @override
  State<TutorTimeline> createState() => _TutorTimelineState();
}

class _TutorTimelineState extends State<TutorTimeline> {
  final _scroll = ScrollController();
  final _atBottom = ValueNotifier(true);
  bool _scheduled = false;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(_scrolled);
  }

  void _scrolled() =>
      _atBottom.value = !_scroll.hasClients || _scroll.offset < 90;
  void _follow() {
    if (_scheduled ||
        !_atBottom.value ||
        !_scroll.hasClients ||
        _scroll.offset == 0) {
      return;
    }
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted &&
          _scroll.hasClients &&
          _atBottom.value &&
          _scroll.offset != 0) {
        _scroll.jumpTo(0);
      }
    });
  }

  Future<void> _latest() async {
    if (widget.cubit.state.historyWindow) {
      await widget.cubit.refresh(latest: true);
    }
    if (!mounted || !_scroll.hasClients) return;
    await AppMotion.scrollTo(context, _scroll, 0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _atBottom.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<TutorChatCubit, TutorChatState>(
    bloc: widget.cubit,
    listenWhen: (a, b) =>
        !identical(a.messages, b.messages) || a.pending != b.pending,
    listener: (_, state) => _follow(),
    child: Stack(
      children: [
        BlocBuilder<TutorChatCubit, TutorChatState>(
          bloc: widget.cubit,
          buildWhen: _structureChanged,
          builder: (context, state) {
            final l = context.l10n;
            if (state.loading) {
              if (state.isDraft && !state.accessLost && !state.unavailable) {
                return TutorPrompts(onPrompt: widget.onPrompt);
              }
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.space4),
                child: NexLingoSkeleton(),
              );
            }
            if ((state.unavailable && state.messages.isEmpty) ||
                state.accessLost ||
                state.historyUnavailable ||
                (state.conversation == null &&
                    (!state.isDraft || state.config?.enabled != true))) {
              return SingleChildScrollView(
                child: TutorNotice(
                  state.unavailable
                      ? l.tutorError9512
                      : state.accessLost
                      ? l.tutorError9500
                      : l.tutorErrorGeneric,
                  action: widget.cubit.load,
                  label: l.tutorRetry,
                ),
              );
            }
            if (state.messages.isEmpty && state.pending == null) {
              return TutorPrompts(onPrompt: widget.onPrompt);
            }
            final pendingCount = state.pending == null ? 0 : 1;
            final indices = <Key, int>{
              for (var i = 0; i < state.messages.length; i++)
                ValueKey<int>(state.messages[i].id):
                    state.messages.length - 1 - i + pendingCount,
              if (pendingCount == 1) const ValueKey('pending'): 0,
              if (state.hasOlder)
                const ValueKey('older'): state.messages.length + pendingCount,
            };
            return ListView.builder(
              controller: _scroll,
              reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(AppSpacing.space4),
              itemCount: indices.length,
              findChildIndexCallback: (key) => indices[key],
              itemBuilder: (context, index) {
                if (pendingCount == 1 && index == 0) {
                  return Align(
                    key: const ValueKey('pending'),
                    alignment: Alignment.centerRight,
                    child: TutorMessageFrame(
                      mine: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(state.pending!.content ?? l.tutorSummary),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            state.uncertain ? l.tutorUncertain : l.tutorSending,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          if (state.uncertain)
                            TextButton.icon(
                              onPressed: state.sending
                                  ? null
                                  : widget.cubit.retrySend,
                              icon: const Icon(Icons.refresh),
                              label: Text(l.tutorRetry),
                            ),
                        ],
                      ),
                    ),
                  );
                }
                final position =
                    state.messages.length - 1 - (index - pendingCount);
                if (position < 0) {
                  return TextButton.icon(
                    key: const ValueKey('older'),
                    onPressed:
                        state.loadingOlder ||
                            state.sending ||
                            state.uncertain ||
                            state.streaming != null
                        ? null
                        : widget.cubit.older,
                    icon: const Icon(Icons.expand_less),
                    label: Text(l.tutorOlder),
                  );
                }
                final id = state.messages[position].id;
                return TutorMessageRow(
                  key: ValueKey<int>(id),
                  cubit: widget.cubit,
                  id: id,
                  position: position,
                );
              },
            );
          },
        ),
        Positioned(
          right: AppSpacing.space4,
          bottom: AppSpacing.space2,
          child: BlocSelector<TutorChatCubit, TutorChatState, bool>(
            bloc: widget.cubit,
            selector: (state) => state.historyWindow,
            builder: (context, historyWindow) => ValueListenableBuilder<bool>(
              valueListenable: _atBottom,
              builder: (context, atBottom, _) => atBottom && !historyWindow
                  ? const SizedBox.shrink()
                  : IconButton.filledTonal(
                      tooltip: context.l10n.tutorLatest,
                      onPressed: _latest,
                      icon: const Icon(Icons.arrow_downward),
                    ),
            ),
          ),
        ),
      ],
    ),
  );
}

// Token-only changes are consumed by the affected row, not the list delegate.
bool _structureChanged(TutorChatState a, TutorChatState b) {
  if (a.loading != b.loading ||
      a.unavailable != b.unavailable ||
      a.accessLost != b.accessLost ||
      a.historyUnavailable != b.historyUnavailable ||
      a.config?.enabled != b.config?.enabled ||
      a.conversation?.id != b.conversation?.id ||
      a.pending != b.pending ||
      a.uncertain != b.uncertain ||
      a.sending != b.sending ||
      a.hasOlder != b.hasOlder ||
      a.loadingOlder != b.loadingOlder ||
      a.streaming?.id != b.streaming?.id ||
      a.messages.length != b.messages.length) {
    return true;
  }
  if (identical(a.messages, b.messages)) return false;
  for (var i = 0; i < a.messages.length; i++) {
    if (a.messages[i].id != b.messages[i].id) return true;
  }
  return false;
}

class TutorMessageRow extends StatelessWidget {
  const TutorMessageRow({
    required this.cubit,
    required this.id,
    this.position,
    super.key,
  });
  final TutorChatCubit cubit;
  final int id;
  final int? position;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<TutorChatCubit, TutorChatState, (TutorMessage?, bool, bool)>(
        bloc: cubit,
        selector: (state) {
          final index = position;
          final message =
              index != null &&
                  index < state.messages.length &&
                  state.messages[index].id == id
              ? state.messages[index]
              : state.messages.where((m) => m.id == id).firstOrNull;
          return (
            message,
            message?.status == TutorMessageStatus.failed && state.canSend,
            message?.status == TutorMessageStatus.streaming && state.waiting,
          );
        },
        builder: (context, selected) => selected.$1 == null
            ? const SizedBox.shrink()
            : TutorMessageView(
                message: selected.$1!,
                waiting: selected.$3,
                onRetry: selected.$2
                    ? () => cubit.retryAnswer(selected.$1!)
                    : null,
              ),
      );
}
