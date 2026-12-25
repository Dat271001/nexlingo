import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';

import '../domain/chat.dart';
import 'chat_detail_cubit.dart';
import 'chat_widgets.dart';

Future<void> showChatSearch(
  BuildContext context,
  ChatDetailCubit cubit, {
  int? target,
}) => showNexLingoBottomSheet<void>(
  context: context,
  builder: (_) => _ChatSearch(cubit, target),
);

class _ChatSearch extends StatefulWidget {
  const _ChatSearch(this.cubit, this.target);
  final ChatDetailCubit cubit;
  final int? target;
  @override
  State<_ChatSearch> createState() => _ChatSearchState();
}

class _ChatSearchState extends State<_ChatSearch> {
  final input = TextEditingController();
  Timer? debounce;
  int revision = 0;
  int? target;
  List<ChatMessage> results = const [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.target != null) unawaited(_load(widget.target));
  }

  @override
  void dispose() {
    debounce?.cancel();
    input.dispose();
    super.dispose();
  }

  void _changed(String query) {
    debounce?.cancel();
    revision++;
    if (query.trim().isEmpty) {
      unawaited(_load(null));
    } else {
      debounce = Timer(const Duration(milliseconds: 320), () => _load(null));
    }
  }

  Future<void> _load(int? id) async {
    debounce?.cancel();
    final request = ++revision;
    final cubit = widget.cubit;
    final query = input.text.trim();
    setState(() {
      target = id;
      error = null;
      results = const [];
      loading = id != null || query.isNotEmpty;
    });
    if (!loading || cubit.isClosed || cubit.state.conversation == null) return;
    final result = id == null
        ? await cubit.repository.search(cubit.conversationId, query)
        : await cubit.repository.around(cubit.conversationId, id);
    if (!mounted || request != revision || cubit.isClosed) return;
    setState(() {
      loading = false;
      results = result.dataOrNull ?? const [];
      if (result.isFailure) error = chatError(context, result.failureOrNull!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<ChatDetailCubit, ChatDetailState>(
      bloc: widget.cubit,
      builder: (_, state) {
        final conversation = state.conversation;
        if (conversation == null) {
          return SafeArea(child: Text(l.chatUnavailable));
        }
        final current = {
          for (final m in state.messages)
            if (m.id != null) m.id: m,
        };
        final items = [
          for (final m in results)
            if (m.id! > conversation.clearedBeforeId)
              current[m.id]?.deleted == true || current[m.id]?.editedAt != null
                  ? current[m.id]!
                  : m,
        ];
        final selected = items.indexWhere((m) => m.id == target);
        Widget row(ChatMessage message) => ListTile(
          selected: message.id == target,
          selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
          title: Text(
            message.deleted
                ? l.chatDeleted
                : message.content ?? message.attachmentName ?? l.chatImage,
            maxLines: target == null ? 3 : null,
            overflow: target == null ? TextOverflow.ellipsis : null,
          ),
          subtitle: message.senderName == null
              ? null
              : Text(message.senderName!),
          onTap: target == null
              ? () {
                  FocusScope.of(context).unfocus();
                  unawaited(_load(message.id));
                }
              : null,
        );
        const center = ValueKey('chatContextTarget');
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: FractionallySizedBox(
              heightFactor: .9,
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () {
                          if (target != null && widget.target == null) {
                            unawaited(_load(null));
                          } else {
                            Navigator.pop(context);
                          }
                        },
                      ),
                      Expanded(
                        child: target == null
                            ? TextField(
                                controller: input,
                                autofocus: true,
                                decoration: InputDecoration(
                                  hintText: l.chatSearch,
                                ),
                                textInputAction: TextInputAction.search,
                                onChanged: _changed,
                                onSubmitted: (_) => _load(null),
                              )
                            : Text(l.chatContext),
                      ),
                    ],
                  ),
                  if (loading) const LinearProgressIndicator(),
                  Expanded(
                    child: error != null
                        ? Center(
                            child: TextButton(
                              onPressed: () => _load(target),
                              child: Text('$error · ${l.vocabRetry}'),
                            ),
                          )
                        : loading
                        ? const SizedBox.shrink()
                        : items.isEmpty
                        ? Center(
                            child: Text(
                              input.text.trim().isEmpty && target == null
                                  ? ''
                                  : l.chatNoResults,
                            ),
                          )
                        : selected < 0
                        ? ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (_, i) => row(items[i]),
                          )
                        : CustomScrollView(
                            center: center,
                            anchor: .35,
                            slivers: [
                              SliverList.builder(
                                itemCount: selected,
                                itemBuilder: (_, i) =>
                                    row(items[selected - i - 1]),
                              ),
                              SliverList.builder(
                                key: center,
                                itemCount: items.length - selected,
                                itemBuilder: (_, i) => row(items[selected + i]),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
