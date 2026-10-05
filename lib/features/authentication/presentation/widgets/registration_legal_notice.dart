import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class RegistrationLegalNotice extends StatefulWidget {
  const RegistrationLegalNotice({
    required this.enabled,
    required this.openExternalLink,
    super.key,
  });

  final bool enabled;
  final Future<bool> Function(Uri) openExternalLink;

  @override
  State<RegistrationLegalNotice> createState() =>
      _RegistrationLegalNoticeState();
}

final class _RegistrationLegalNoticeState
    extends State<RegistrationLegalNotice> {
  final _termsTap = TapGestureRecognizer();
  final _privacyTap = TapGestureRecognizer();
  bool _openingLink = false;

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _open(Uri uri) async {
    if (_openingLink || !widget.enabled) return;
    setState(() => _openingLink = true);
    var opened = false;
    try {
      opened = await widget.openExternalLink(uri);
    } catch (_) {
      // Match Profile's recoverable platform-launch failure presentation.
    } finally {
      if (mounted) {
        setState(() => _openingLink = false);
        if (!opened) {
          AppNotification.showError(
            message: context.l10n.profileOpenLinkFailed,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final enabled = widget.enabled && !_openingLink;
    _termsTap.onTap = enabled ? () => _open(AppExternalLinks.terms) : null;
    _privacyTap.onTap = enabled ? () => _open(AppExternalLinks.privacy) : null;
    final linkStyle = TextStyle(
      color: enabled
          ? theme.colorScheme.primary
          : theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );

    return Text.rich(
      key: const Key('registrationLegalNotice'),
      TextSpan(
        children: [
          TextSpan(text: l.registrationLegalPrefix),
          TextSpan(
            text: l.registrationLegalTerms,
            style: linkStyle,
            recognizer: _termsTap,
          ),
          TextSpan(text: l.registrationLegalJoiner),
          TextSpan(
            text: l.registrationLegalPrivacy,
            style: linkStyle,
            recognizer: _privacyTap,
          ),
          TextSpan(text: l.registrationLegalSuffix),
        ],
      ),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontSize: 11,
        height: 1.4,
      ),
    );
  }
}
