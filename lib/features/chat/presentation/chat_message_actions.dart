import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/chat.dart';
import 'chat_detail_cubit.dart';

enum _Action { edit, delete, report }

Future<void> showChatMessageActions(
  BuildContext context,
  ChatDetailCubit cubit,
  ChatMessage message, {
  required ValueChanged<ChatMessage> onReply,
}) async {
  if (!message.actionable || cubit.isClosed) return;
  final l = context.l10n;
  final own = message.senderId == cubit.userId;
  if (own != message.mine) return;
  final action = await showNexLingoBottomSheet<_Action>(
    context: context,
    builder: (sheet) {
      final error = Theme.of(sheet).colorScheme.error;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cubit.state.conversation?.canSend == true)
                ListTile(
                  leading: const Icon(Icons.reply),
                  title: Text(l.chatReply),
                  onTap: () {
                    Navigator.pop(sheet);
                    final current = cubit.state.messages
                        .where((m) => m.id == message.id)
                        .firstOrNull;
                    if (current != null &&
                        current.actionable &&
                        !cubit.isClosed) {
                      onReply(current);
                    }
                  },
                ),
              if (own && cubit.state.conversation?.canSend == true)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.chatEdit),
                  onTap: () => Navigator.pop(sheet, _Action.edit),
                ),
              if (own)
                ListTile(
                  leading: Icon(Icons.delete_outline, color: error),
                  title: Text(l.chatDelete),
                  textColor: error,
                  onTap: () => Navigator.pop(sheet, _Action.delete),
                )
              else
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(l.chatReport),
                  onTap: () => Navigator.pop(sheet, _Action.report),
                ),
            ],
          ),
        ),
      );
    },
  );
  if (action == null || !context.mounted || cubit.isClosed) return;
  final current = cubit.state.messages
      .where((m) => m.id == message.id)
      .firstOrNull;
  if (current == null || !current.actionable) return;
  await showDialog<NexLingoDialogResult>(
    context: context,
    builder: (_) => _MessageDialog(action, current, cubit),
  );
}

class _MessageDialog extends StatefulWidget {
  const _MessageDialog(this.action, this.message, this.cubit);
  final _Action action;
  final ChatMessage message;
  final ChatDetailCubit cubit;

  @override
  State<_MessageDialog> createState() => _MessageDialogState();
}

class _MessageDialogState extends State<_MessageDialog> {
  static const _support = 'phanthanhsonu@gmail.com';
  late String _draft = widget.message.content ?? '';
  String? _error;
  bool _saving = false;

  Future<bool> _report() async {
    // Only include identifiers. The user reviews and sends the email themselves.
    final m = widget.message;
    final subject = Uri.encodeComponent(
      'NexLingo - ${context.l10n.chatReport} #${m.conversationId}/${m.id}',
    );
    try {
      return await launchUrl(
        Uri(scheme: 'mailto', path: _support, query: 'subject=$subject'),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      return false;
    }
  }

  Future<bool> _submit() async {
    final l = context.l10n;
    final cubit = widget.cubit;
    if (cubit.isClosed || cubit.state.conversation == null) return true;
    final text = _draft.trim();
    if (widget.action == _Action.edit && !validChatEdit(text)) {
      setState(() => _error = l.chatEditInvalid);
      return false;
    }
    setState(() => _saving = true);
    final done = await switch (widget.action) {
      _Action.edit => cubit.editMessage(widget.message, text),
      _Action.delete => cubit.recallMessage(widget.message),
      _Action.report => _report(),
    };
    if (mounted && !done) {
      setState(() {
        _saving = false;
        _error = widget.action == _Action.report
            ? l.chatReportUnavailable
            : l.chatConnectionError;
      });
    }
    return done;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (title, label, icon) = switch (widget.action) {
      _Action.edit => (l.chatEdit, l.profileSave, Icons.edit_outlined),
      _Action.delete => (l.chatDelete, l.chatDelete, Icons.delete_outline),
      _Action.report => (l.chatReport, l.chatReportOpen, Icons.flag_outlined),
    };
    return NexLingoDialog(
      title: title,
      icon: icon,
      primaryKey: const Key('chatActionConfirm'),
      primaryLabel: label,
      secondaryLabel: l.profileCancel,
      destructive: widget.action == _Action.delete,
      onPrimary: _submit,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.action == _Action.edit)
            TextFormField(
              key: const Key('chatEditInput'),
              initialValue: _draft,
              autofocus: true,
              readOnly: _saving,
              minLines: 2,
              maxLines: 5,
              maxLength: 2000,
              decoration: InputDecoration(labelText: l.chatComposer),
              onChanged: (value) {
                _draft = value;
                if (_error != null) setState(() => _error = null);
              },
            )
          else
            Text(
              widget.action == _Action.delete
                  ? l.chatDeletePrompt
                  : l.chatReportPrompt,
            ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            if (widget.action == _Action.report)
              SelectableText(
                '$_support\n#${widget.message.conversationId}/${widget.message.id}',
              ),
          ],
        ],
      ),
    );
  }
}
