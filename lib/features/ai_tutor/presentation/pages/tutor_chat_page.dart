import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

import '../../domain/tutor.dart';
import '../bloc/tutor_chat_cubit.dart';
import '../navigation/tutor_presentation.dart';
import '../widgets/tutor_appearance.dart';
import '../widgets/tutor_chat_context.dart';
import '../widgets/tutor_composer.dart';
import '../widgets/tutor_documents.dart';
import '../widgets/tutor_limit_dialog.dart';
import '../widgets/tutor_states.dart';
import '../widgets/tutor_status_footer.dart';
import '../widgets/tutor_timeline.dart';
import '../widgets/tutor_toolbar.dart';

/// Owns the chat lifetime and side effects, not delta-by-delta rendering.
class TutorChatPage extends StatefulWidget {
  const TutorChatPage({
    required this.repository,
    required this.realtime,
    this.conversationId,
    this.materialId,
    this.questionContext,
    this.onHistory,
    this.onNew,
    this.onConversation,
    super.key,
  });
  final TutorRepository repository;
  final TutorRealtime realtime;
  final int? conversationId, materialId;
  final TutorQuestionContext? questionContext;
  final VoidCallback? onHistory, onNew;
  final ValueChanged<int>? onConversation;
  @override
  State<TutorChatPage> createState() => _TutorChatPageState();
}

class _TutorChatPageState extends State<TutorChatPage>
    with WidgetsBindingObserver {
  late final cubit = TutorChatCubit(
    widget.repository,
    widget.realtime,
    conversationId: widget.conversationId,
    materialId: widget.materialId,
    questionContext: widget.questionContext,
  )..load();
  final draft = TextEditingController();
  bool _visible = true, _documentsOpen = false;
  int _notice = 0, _accepted = 0;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled && widget.questionContext != null) {
      _prefilled = true;
      draft.text = context.l10n.tutorQuestionPrompt;
    }
    _visible =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    _sync();
  }

  void _sync() {
    final life = WidgetsBinding.instance.lifecycleState;
    cubit.setActive(
      (_visible || _documentsOpen) &&
          (life == null || life == AppLifecycleState.resumed),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  Future<void> _documents() async {
    _documentsOpen = true;
    _sync();
    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => TutorDocumentsSheet(cubit: cubit),
      );
    } finally {
      _documentsOpen = false;
      if (mounted) _sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(cubit.close());
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<TutorChatCubit, TutorChatState>(
    bloc: cubit,
    listenWhen: (a, b) =>
        a.notice != b.notice ||
        a.accepted != b.accepted ||
        a.accessLost != b.accessLost ||
        a.conversation?.id != b.conversation?.id,
    listener: (context, state) {
      if (state.conversation != null) {
        widget.onConversation?.call(state.conversation!.id);
      }
      if (state.accessLost || state.accepted != _accepted) draft.clear();
      _accepted = state.accepted;
      if (state.failure != null && state.notice != _notice) {
        _notice = state.notice;
        final issue = TutorIssue.details(state.failure);
        if (issue?.isLimit == true) {
          unawaited(showTutorLimit(context, issue!));
        } else {
          AppNotification.showError(
            message: tutorError(context, state.failure),
          );
        }
      }
    },
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: Theme.of(context).colorScheme.tutorBackdrop,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: TutorToolbar(onHistory: widget.onHistory),
        body: TutorWidth(
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                BlocSelector<
                  TutorChatCubit,
                  TutorChatState,
                  TutorConversation?
                >(
                  bloc: cubit,
                  selector: (state) => state.conversation,
                  builder: (context, conversation) =>
                      conversation?.documents.isNotEmpty == true
                      ? ListTile(
                          dense: true,
                          leading: const Icon(Icons.description_outlined),
                          title: Text(
                            conversation!.document?.title ??
                                context.l10n.tutorDocuments,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _documents,
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: TutorTimeline(
                    cubit: cubit,
                    onPrompt: (text) {
                      draft.value = TextEditingValue(
                        text: text,
                        selection: TextSelection.collapsed(offset: text.length),
                      );
                    },
                  ),
                ),
                TutorStatusFooter(cubit: cubit),
                TutorChatContext(cubit: cubit, onNew: widget.onNew),
                RepaintBoundary(
                  child: TutorComposerPanel(cubit: cubit, controller: draft),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
