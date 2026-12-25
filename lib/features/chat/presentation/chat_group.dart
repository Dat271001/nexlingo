import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

import '../domain/chat.dart';
import 'chat_detail_cubit.dart';
import 'chat_widgets.dart';

Future<ChatConversation?> editChatGroup(
  BuildContext context,
  ChatRepository repository, {
  ChatConversation? group,
  List<ChatContact>? contacts,
}) async {
  final l = context.l10n;
  final revision = repository.revision;
  final creating = group == null;
  final adding = !creating && contacts != null;
  final title = creating
      ? l.chatCreateGroup
      : adding
      ? l.chatAddMembers
      : l.chatRename;
  final existing = group?.members.map((m) => m.id).toSet() ?? <int>{};
  final candidates = contacts
      ?.where((c) => c.canChat && !existing.contains(c.counterpartId))
      .toList();
  final ids = <int>{};
  var name = group?.counterpartName ?? '';
  ChatConversation? saved;
  String? error;
  await showDialog<NexLingoDialogResult>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, update) => NexLingoDialog(
        title: title,
        icon: Icons.groups_outlined,
        primaryLabel: l.profileSave,
        secondaryLabel: l.profileCancel,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!adding)
              TextFormField(
                initialValue: name,
                maxLength: 150,
                decoration: InputDecoration(labelText: l.chatGroupName),
                onChanged: (value) => name = value,
              ),
            if (creating) Text(l.chatGroupMinimum),
            if (candidates != null)
              if (candidates.isEmpty)
                Text(l.chatNoContacts)
              else
                SizedBox(
                  height: 220,
                  width: double.maxFinite,
                  child: ListView.builder(
                    itemCount: candidates.length,
                    itemBuilder: (_, index) {
                      final person = candidates[index];
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(person.fullName),
                        value: ids.contains(person.counterpartId),
                        onChanged: (checked) => update(() {
                          if (checked == true) {
                            ids.add(person.counterpartId);
                          } else {
                            ids.remove(person.counterpartId);
                          }
                        }),
                      );
                    },
                  ),
                ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        onPrimary: () async {
          if (repository.revision != revision) return true;
          if ((!adding && (name.trim().isEmpty || name.trim().length > 150)) ||
              (creating && ids.length < 2) ||
              (adding && ids.isEmpty) ||
              ids.length + (creating ? 1 : existing.length) > 100) {
            update(() => error = l.chatGroupError);
            return false;
          }
          final result = creating
              ? await repository.createGroup(name, ids.toList())
              : adding
              ? await repository.addMembers(group.id, ids.toList())
              : await repository.renameGroup(group.id, name);
          if (!context.mounted || repository.revision != revision) return true;
          saved = result.dataOrNull;
          if (result.isFailure) {
            update(() => error = chatError(context, result.failureOrNull!));
          }
          return result.isSuccess;
        },
      ),
    ),
  );
  return saved;
}

enum _GroupAction { rename, photo, removePhoto, add, remove }

Future<bool> showChatGroup(BuildContext context, ChatDetailCubit cubit) async {
  final l = context.l10n;
  final repository = cubit.repository;
  bool active() =>
      context.mounted &&
      !cubit.isClosed &&
      cubit.state.conversation?.isGroup == true;
  final choice = await showNexLingoBottomSheet<(_GroupAction, ChatMember?)>(
    context: context,
    builder: (sheet) => BlocBuilder<ChatDetailCubit, ChatDetailState>(
      bloc: cubit,
      buildWhen: (a, b) => a.conversation != b.conversation,
      builder: (_, state) {
        final group = state.conversation;
        if (group == null) return Text(l.chatUnavailable);
        final admin = group.members.any((m) => m.id == cubit.userId && m.admin);
        void choose(_GroupAction action, [ChatMember? member]) =>
            Navigator.pop(sheet, (action, member));
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(group.counterpartName),
                subtitle: Text('${l.chatMembers} (${group.members.length})'),
              ),
              if (admin) ...[
                ListTile(
                  leading: const Icon(Icons.person_add_outlined),
                  title: Text(l.chatAddMembers),
                  onTap: () => choose(_GroupAction.add),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.chatRename),
                  onTap: () => choose(_GroupAction.rename),
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l.chatAvatar),
                  onTap: () => choose(_GroupAction.photo),
                ),
                if (group.counterpartAvatar != null)
                  ListTile(
                    leading: const Icon(Icons.hide_image_outlined),
                    title: Text(l.chatRemoveAvatar),
                    onTap: () => choose(_GroupAction.removePhoto),
                  ),
              ],
              for (final member in group.members)
                ListTile(
                  leading: ChatAvatar(
                    name: member.name,
                    url: member.avatar,
                    size: 36,
                  ),
                  title: Text(member.name),
                  subtitle: member.admin ? Text(l.chatAdmin) : null,
                  trailing: member.id == cubit.userId || admin
                      ? IconButton(
                          tooltip: member.id == cubit.userId
                              ? l.chatLeave
                              : l.chatRemoveMember,
                          icon: Icon(
                            member.id == cubit.userId
                                ? Icons.logout
                                : Icons.person_remove_outlined,
                          ),
                          onPressed: () => choose(_GroupAction.remove, member),
                        )
                      : null,
                ),
            ],
          ),
        );
      },
    ),
  );
  if (!context.mounted || choice == null || !active()) return false;
  final (action, member) = choice;
  final group = cubit.state.conversation!;
  ChatConversation? updated;
  switch (action) {
    case _GroupAction.remove:
      final leaving = member!.id == cubit.userId;
      final label = leaving ? l.chatLeave : l.chatRemoveMember;
      final confirmed = await showNexLingoDialog(
        context: context,
        title: label,
        message: leaving ? group.counterpartName : member.name,
        primaryLabel: label,
        secondaryLabel: l.profileCancel,
        destructive: true,
      );
      if (!active() || confirmed != NexLingoDialogResult.primary) return false;
      final result = await repository.removeMember(group.id, member.id);
      if (!context.mounted || cubit.isClosed) return false;
      if (result.isFailure) {
        AppNotification.showError(
          message: chatError(context, result.failureOrNull!),
        );
        return false;
      }
      cubit.onChanged();
      if (!leaving) await cubit.refresh();
      return leaving;
    case _GroupAction.rename:
      updated = await editChatGroup(context, repository, group: group);
    case _GroupAction.add:
      final contacts = await repository.contacts(refresh: true);
      if (!context.mounted || !active()) return false;
      if (contacts.isFailure) {
        AppNotification.showError(
          message: chatError(context, contacts.failureOrNull!),
        );
        return false;
      }
      updated = await editChatGroup(
        context,
        repository,
        group: group,
        contacts: contacts.dataOrNull,
      );
    case _GroupAction.photo:
    case _GroupAction.removePhoto:
      final result = await _avatar(cubit, action == _GroupAction.removePhoto);
      if (result == null || !context.mounted || !active()) return false;
      if (result.isFailure) {
        AppNotification.showError(
          message: chatError(context, result.failureOrNull!),
        );
        return false;
      }
      updated = result.dataOrNull;
  }
  if (updated != null && active()) {
    cubit.applyConversation(updated);
    cubit.onChanged();
  }
  return false;
}

Future<Result<ChatConversation>?> _avatar(
  ChatDetailCubit cubit,
  bool remove,
) async {
  final repository = cubit.repository;
  String? url;
  if (!remove) {
    final picked = await repository.chooseImage();
    if (picked.isFailure) return Result.failure(picked.failureOrNull!);
    if (picked.dataOrNull == null ||
        cubit.isClosed ||
        cubit.state.conversation == null) {
      return null;
    }
    final uploaded = await repository.upload(
      picked.dataOrNull!,
      onProgress: (_) {},
    );
    if (uploaded.isFailure) return Result.failure(uploaded.failureOrNull!);
    url = uploaded.dataOrNull!.url;
  }
  if (cubit.isClosed || cubit.state.conversation == null) return null;
  return repository.groupAvatar(cubit.conversationId, url);
}
