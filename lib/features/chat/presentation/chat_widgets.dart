import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import '../domain/chat.dart';

String chatError(BuildContext context, AppFailure failure) {
  final l = context.l10n;
  if (failure.cause case ChatIssue(:final code)) {
    return switch (code) {
      9451 => l.chatPlanRequired,
      9452 => l.chatNotAllowed,
      9453 => l.chatUnavailable,
      9454 => l.chatInvalid,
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

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    required this.message,
    required this.read,
    required this.onRetry,
    required this.onCancelUpload,
    super.key,
  });
  final ChatMessage message;
  final bool read;
  final VoidCallback onRetry, onCancelUpload;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, m = message, colors = Theme.of(context).colorScheme;
    final status = m.delivery == ChatDelivery.sending
        ? l.chatSending
        : m.delivery == ChatDelivery.failed
        ? (m.uncertain ? l.chatUncertain : l.chatFailed)
        : read
        ? l.chatRead
        : l.chatSent;
    return Align(
      alignment: m.mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .72 > 440
              ? 440
              : MediaQuery.sizeOf(context).width * .72,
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
                      ? colors.primaryContainer.withValues(alpha: .65)
                      : colors.surfaceContainerLow,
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
                    if (m.attachmentUrl != null || m.localImage != null) ...[
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ChatImagePreview(message: m),
                          ),
                        ),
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
                    if (m.content != null)
                      Text(
                        m.content!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3, left: 2, right: 2),
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (m.createdAt != null)
                      Text(
                        DateFormat.Hm().format(m.createdAt!.toLocal()),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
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
      ),
    );
  }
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
  );
}
