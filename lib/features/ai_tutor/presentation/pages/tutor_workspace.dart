import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/system_ui/status_bar_region.dart';
import '../../domain/tutor.dart';
import '../bloc/tutor_list_cubit.dart';
import '../navigation/tutor_presentation.dart';
import '../pages/tutor_chat_page.dart';
import '../pages/tutor_list_page.dart';
import '../widgets/tutor_appearance.dart';

class TutorWorkspace extends StatefulWidget {
  const TutorWorkspace({
    required this.repository,
    required this.realtime,
    this.conversationId,
    this.materialId,
    this.questionContext,
    super.key,
  });
  final TutorRepository repository;
  final TutorRealtime realtime;
  final int? conversationId, materialId;
  final TutorQuestionContext? questionContext;

  @override
  State<TutorWorkspace> createState() => TutorWorkspaceState();
}

class TutorWorkspaceState extends State<TutorWorkspace> {
  final _scaffold = GlobalKey<ScaffoldState>();
  late int? _id = widget.conversationId;
  TutorListCubit? _historyCubit;

  @override
  void dispose() {
    final history = _historyCubit;
    if (history != null) unawaited(history.close());
    super.dispose();
  }

  bool dismissDrawer() {
    if (_scaffold.currentState?.isDrawerOpen != true) return false;
    _scaffold.currentState?.closeDrawer();
    return true;
  }

  void _select(int? id) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (id != null && id == _id) {
      dismissDrawer();
      return;
    }
    context.pushReplacement(
      id == null ? TutorLocations.create() : TutorLocations.conversation(id),
    );
  }

  void _history() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(
      () =>
          _historyCubit ??= TutorListCubit(widget.repository, widget.realtime),
    );
    unawaited(_historyCubit!.load());
    _scaffold.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: widget.questionContext != null && Navigator.canPop(context),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !dismissDrawer()) context.go(AppRoutes.home);
    },
    child: Scaffold(
      key: _scaffold,
      resizeToAvoidBottomInset: false,
      drawerEnableOpenDragGesture: false,
      drawerScrimColor: Colors.black.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? .22 : .48,
      ),
      drawer: Drawer(
        backgroundColor: Theme.of(context).colorScheme.tutorPaper,
        surfaceTintColor: Colors.transparent,
        width: (MediaQuery.sizeOf(context).width * .86).clamp(240, 360),
        semanticLabel: context.l10n.tutorHistory,
        child: StatusBarRegion(
          backgroundColor: Theme.of(context).colorScheme.tutorPaper,
          navigationBarIconBrightness:
              Theme.of(context).brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
          child: SafeArea(
            child: _historyCubit == null
                ? const SizedBox.shrink()
                : TutorListPage(
                    controller: _historyCubit,
                    repository: widget.repository,
                    realtime: widget.realtime,
                    embedded: true,
                    selectedId: _id,
                    onSelect: _select,
                    onNew: () => _select(null),
                    onClose: () => _scaffold.currentState?.closeDrawer(),
                    onDeleted: (id) {
                      if (_id == id) _select(null);
                    },
                  ),
          ),
        ),
      ),
      body: TutorChatPage(
        repository: widget.repository,
        realtime: widget.realtime,
        conversationId: widget.conversationId,
        materialId: widget.materialId,
        questionContext: widget.questionContext,
        onHistory: _history,
        onNew: () => _select(null),
        onConversation: (id) => _id = id,
      ),
    ),
  );
}
