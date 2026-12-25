import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:url_launcher/url_launcher.dart';
import '../domain/chat.dart';

String chatError(BuildContext context, AppFailure failure) {
  final l = context.l10n;
  if (failure.cause case ChatIssue(:final code)) {
    return switch (code) {
      9451 => l.chatPlanRequired,
      9452 => l.chatNotAllowed,
      9453 => l.chatUnavailable,
      9454 || 9458 || 9459 => l.chatInvalid,
      9460 => l.chatMessageMissing,
      9461 || 9462 || 9463 || 9466 => l.chatNotAllowed,
      9464 || 9465 => l.chatGroupError,
      9455 => l.chatRateLimit,
      9457 => l.chatReadOnly,
      _ => l.chatConnectionError,
    };
  }
  if (failure.cause case ProfileUpdateIssue.imageTooLarge) {
    return l.profileImageTooLarge;
  }
  if (failure.cause case ProfileUpdateIssue.photoPermissionBlocked) {
    return l.profilePhotoPermissionBlocked;
  }
  if (failure.cause case ProfileUpdateIssue.photoPermissionDenied) {
    return l.profilePhotoPermissionDenied;
  }
  if (failure.cause case ProfileUpdateIssue.imagePickerUnavailable) {
    return l.profileImagePickerUnavailable;
  }
  return failure.code == AppErrorCode.timeout
      ? l.authRequestTimeout
      : l.chatConnectionError;
}

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({required this.name, this.url, this.size = 40, super.key});
  final String name;
  final String? url;
  final double size;
  @override
  Widget build(BuildContext context) => ClipOval(
    child: AppNetworkImage(
      url: url,
      width: size,
      height: size,
      errorWidget: ColoredBox(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: Center(
          child: Text(
            name.trim().isEmpty
                ? '?'
                : name.trim().characters.first.toUpperCase(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    ),
  );
}

PreferredSizeWidget chatConversationAppBar(
  BuildContext context, {
  String? name,
  String? avatar,
  List<Widget>? actions,
}) => nexLingoAppBar(
  context,
  actions: actions,
  centerTitle: false,
  toolbarHeight: MediaQuery.textScalerOf(context).scale(27) + 24 < 56
      ? 56
      : MediaQuery.textScalerOf(context).scale(27) + 24,
  title: Row(
    children: [
      if (name != null) ...[
        ChatAvatar(name: name, url: avatar, size: 32),
        const SizedBox(width: 8),
      ],
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name ?? context.l10n.chatTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (MediaQuery.textScalerOf(context).scale(11) <= 16.5)
              Text(
                context.l10n.chatSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    ],
  ),
);

Future<bool?> showChatAttachmentPicker(BuildContext context) =>
    showNexLingoBottomSheet<bool>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(sheet.l10n.chatImage),
              onTap: () => Navigator.pop(sheet, false),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: Text(sheet.l10n.chatFile),
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      ),
    );

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.enabled,
    this.hasAttachment = false,
    this.onAttach,
    this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled, hasAttachment;
  final VoidCallback? onAttach, onSend;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.x2Large),
      borderSide: BorderSide(
        color: colors.outlineVariant.withValues(alpha: .8),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            tooltip: l.chatAttach,
            onPressed: enabled ? onAttach : null,
            icon: const Icon(Icons.attach_file_rounded),
          ),
          Expanded(
            child: TextField(
              key: const Key('chatComposer'),
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: l.chatComposer,
                counterText: '',
                isDense: true,
                constraints: const BoxConstraints(minHeight: 48),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                filled: true,
                fillColor: colors.surface,
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(color: colors.primary),
                ),
                disabledBorder: border.copyWith(
                  borderSide: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: .45),
                  ),
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (_, value, _) => IconButton(
                    key: const Key('chatSend'),
                    tooltip: l.chatSend,
                    onPressed:
                        enabled &&
                            validChatContent(
                              value.text,
                              hasImage: hasAttachment,
                            )
                        ? onSend
                        : null,
                    color: colors.primary,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    required this.message,
    required this.read,
    required this.onRetry,
    required this.onCancelUpload,
    this.onLongPress,
    this.senderName,
    this.senderAvatar,
    this.onReplyTap,
    this.showStatus = true,
    super.key,
  });
  final ChatMessage message;
  final bool read;
  final bool showStatus;
  final VoidCallback onRetry, onCancelUpload;
  final VoidCallback? onLongPress, onReplyTap;
  final String? senderName, senderAvatar;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, m = message, colors = Theme.of(context).colorScheme;
    if (m.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          m.content ?? '',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }
    final status = m.delivery == ChatDelivery.sending
        ? l.chatSending
        : m.delivery == ChatDelivery.failed
        ? (m.uncertain ? l.chatUncertain : l.chatFailed)
        : read
        ? l.chatRead
        : l.chatSent;
    final name = m.senderName?.trim().isNotEmpty == true
        ? m.senderName!
        : senderName ?? '';
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: (MediaQuery.sizeOf(context).width * .72).clamp(0, 440),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: m.mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: m.mine
                    ? Color.alphaBlend(
                        colors.primary.withValues(alpha: .08),
                        colors.surface,
                      )
                    : colors.surface,
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: .6),
                ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(m.mine ? 16 : 4),
                  bottomRight: Radius.circular(m.mine ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!m.mine && name.isNotEmpty) ...[
                    Text(
                      name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (m.replyTo case final reply?)
                    InkWell(
                      onTap: onReplyTap,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reply.sender ?? l.chatReply,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: colors.primary),
                            ),
                            Text(
                              reply.deleted
                                  ? l.chatDeleted
                                  : reply.text ?? l.chatImage,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (m.deleted)
                    Text(
                      l.chatDeleted,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (!m.deleted &&
                      (m.attachmentUrl != null || m.localImage != null)) ...[
                    if (m.localImage?.isImage == false ||
                        (m.attachmentType != null &&
                            m.attachmentType != 'IMAGE'))
                      ChatFileLink(message: m)
                    else
                      _AttachmentPreviewLink(
                        message: m,
                        child: SizedBox(
                          width: 220,
                          height: 160,
                          child: m.attachmentUrl != null
                              ? AppNetworkImage(
                                  url: m.attachmentUrl,
                                  semanticLabel: l.chatImage,
                                  borderRadius: BorderRadius.circular(8),
                                )
                              : Image.memory(
                                  m.localImage!.bytes,
                                  fit: BoxFit.cover,
                                  cacheWidth: 440,
                                  errorBuilder: (_, _, _) =>
                                      const Icon(Icons.broken_image_outlined),
                                ),
                        ),
                      ),
                    if (m.delivery == ChatDelivery.sending &&
                        m.attachmentUrl == null)
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: m.uploadProgress,
                            ),
                          ),
                          IconButton(
                            tooltip: l.cancelUpload,
                            onPressed: onCancelUpload,
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    if (m.content != null) const SizedBox(height: 8),
                  ],
                  if (!m.deleted && m.content != null)
                    Text(
                      m.content!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: colors.onSurface),
                    ),
                  if (!m.deleted && m.editedAt != null)
                    Text(
                      l.chatEdited,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  if (m.createdAt != null &&
                      (!m.mine ||
                          showStatus ||
                          m.delivery != ChatDelivery.sent)) ...[
                    const SizedBox(height: 8),
                    Text(
                      DateFormat.Hm().format(m.createdAt!.toLocal()),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!m.deleted &&
                m.mine &&
                (showStatus || m.delivery != ChatDelivery.sent))
              Padding(
                padding: const EdgeInsets.only(top: 3, left: 2, right: 2),
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (m.mine)
                      Text(
                        status,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: m.delivery == ChatDelivery.failed
                              ? colors.error
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    if (m.mine && m.delivery == ChatDelivery.failed)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          tooltip: l.vocabRetry,
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh, size: 18),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    final bubble = GestureDetector(
      onLongPress: m.actionable ? onLongPress : null,
      child: content,
    );
    return Align(
      alignment: m.mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: m.mine
          ? bubble
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: ChatAvatar(
                    name: name,
                    url: m.senderAvatar ?? senderAvatar,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: bubble),
              ],
            ),
    );
  }
}

class ChatFileLink extends StatelessWidget {
  const ChatFileLink({required this.message, super.key});
  final ChatMessage message;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(message.attachmentUrl ?? '');
    try {
      if (uri != null &&
          uri.scheme == 'https' &&
          uri.host.isNotEmpty &&
          uri.userInfo.isEmpty &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on Exception {
      // The device may have no handler for an attachment.
    }
    if (context.mounted) {
      AppNotification.showError(message: context.l10n.chatFileError);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: message.attachmentUrl == null ? null : () => _open(context),
    icon: const Icon(Icons.attach_file),
    label: Text(
      message.attachmentName ?? context.l10n.chatFile,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

final class _AttachmentPreviewLink extends StatelessWidget {
  const _AttachmentPreviewLink({required this.message, required this.child});
  final ChatMessage message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final mobile =
        platform == TargetPlatform.iOS ||
        platform == TargetPlatform.android ||
        platform == TargetPlatform.macOS;
    final reduced = AppMotion.reducedMotion(context);
    if (mobile || reduced) {
      // Keep the platform route (including interactive Back) for touch navigation.
      return InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ChatImagePreview(message: message),
          ),
        ),
        child: _AttachmentHero(message: message, child: child),
      );
    }
    return OpenContainer<void>(
      closedColor: Theme.of(context).colorScheme.surface,
      openColor: Theme.of(context).colorScheme.surface,
      closedElevation: 0,
      openElevation: 0,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      transitionDuration: AppMotion.screen,
      closedBuilder: (_, _) => child,
      openBuilder: (_, _) => ChatImagePreview(message: message),
    );
  }
}

final class _AttachmentHero extends StatelessWidget {
  const _AttachmentHero({required this.message, required this.child});
  final ChatMessage message;
  final Widget child;
  @override
  Widget build(BuildContext context) => AppMotion.reducedMotion(context)
      ? child
      : Hero(
          tag: ('chat-image', message.conversationId, message.key),
          transitionOnUserGestures: true,
          child: child,
        );
}

class ChatImagePreview extends StatelessWidget {
  const ChatImagePreview({required this.message, super.key});
  final ChatMessage message;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.chatPreview)),
    body: SafeArea(
      child: Center(
        child: InteractiveViewer(
          minScale: .5,
          maxScale: 4,
          child: _AttachmentHero(
            message: message,
            child: message.attachmentUrl != null
                ? AppNetworkImage(
                    url: message.attachmentUrl,
                    width: MediaQuery.sizeOf(context).width,
                    height: MediaQuery.sizeOf(context).height * .7,
                    fit: BoxFit.contain,
                  )
                : Image.memory(
                    message.localImage!.bytes,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
          ),
        ),
      ),
    ),
  );
}
