import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/personal_information_cubit.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

final class PersonalInformationPage extends StatelessWidget {
  const PersonalInformationPage({this.repository, super.key});
  final ProfileRepository? repository;

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, state) {
      final user = state is SessionAuthenticated ? state.user : null;
      return user != null && repository != null
          ? _PersonalInformationEditor(
              key: ValueKey(user.id),
              repository: repository!,
              user: user,
            )
          : _InformationScaffold(child: _InformationSummary(user: user));
    },
  );
}

final class _InformationScaffold extends StatelessWidget {
  const _InformationScaffold({
    required this.child,
    this.editAction,
    this.fullBody = false,
  });
  final Widget child;
  final Widget? editAction;
  final bool fullBody;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final title = context.l10n.profilePersonalInformation;
      final titleStyle =
          theme.appBarTheme.titleTextStyle ??
          AppTypography.appBarTitle(Colors.white);
      final painter =
          TextPainter(
            text: TextSpan(text: title, style: titleStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(
            maxWidth:
                (constraints.maxWidth -
                        AppMetrics.appBarHeight * 2 -
                        AppSpacing.space4 * 2)
                    .clamp(1, double.infinity),
          );
      final titleLines = painter.computeLineMetrics().length;
      final toolbarHeight = (painter.height + AppSpacing.space4).clamp(
        AppMetrics.appBarHeight,
        double.infinity,
      );
      painter.dispose();
      return Scaffold(
        key: const Key('profileInformationPage'),
        backgroundColor: theme.colorScheme.surface,
        appBar: nexLingoAppBar(
          context,
          title: Text(title, maxLines: titleLines),
          centerTitle: true,
          leadingWidth: AppMetrics.appBarHeight,
          titleSpacing: AppSpacing.space4,
          toolbarHeight: toolbarHeight,
          actions: [?editAction],
          leading: BackButton(
            key: const Key('profileInformationBack'),
            onPressed: () {
              final route = ModalRoute.of(context);
              if (route?.popDisposition == RoutePopDisposition.doNotPop) {
                route!.onPopInvokedWithResult(false, null);
              } else if (context.canPop()) {
                Navigator.of(context).maybePop();
              } else {
                context.go(AppRoutes.profile);
              }
            },
          ),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (!fullBody)
              IgnorePointer(
                child: Opacity(
                  opacity: theme.brightness == Brightness.dark ? .12 : 1,
                  child: Image.asset(
                    'assets/images/profile_information_landscape.png',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            SafeArea(
              top: false,
              child: fullBody
                  ? Center(child: child)
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: ContentConstraints.formMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space5),
                            child: child,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    },
  );
}

final class _InformationField extends StatelessWidget {
  const _InformationField({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.space2),
        InputDecorator(
          decoration: _informationDecoration(context, icon: icon, locked: true),
          child: SelectableText(
            value.trim().isEmpty
                ? context.l10n.profileNotProvided
                : value.trim(),
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

InputDecoration _informationDecoration(
  BuildContext context, {
  required IconData icon,
  bool locked = false,
}) {
  final colors = Theme.of(context).colorScheme;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.small),
    borderSide: BorderSide(color: colors.outlineVariant),
  );
  return InputDecoration(
    filled: true,
    fillColor: locked ? colors.surfaceContainerHigh : colors.surface,
    prefixIcon: Icon(
      icon,
      color: colors.onSurfaceVariant,
      size: AppMetrics.iconSmall,
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.space4,
      vertical: AppSpacing.space4,
    ),
    border: border,
    enabledBorder: border,
    disabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: colors.primary),
    ),
  );
}

final class _InformationSummary extends StatelessWidget {
  const _InformationSummary({required this.user, this.showPhone = false});
  final AuthenticatedUser? user;
  final bool showPhone;
  @override
  Widget build(BuildContext context) => _InformationFrame(
    scenic: true,
    children: [
      _InformationRow(
        label: context.l10n.fullNameLabel,
        value: user?.fullName ?? '',
        icon: Icons.person_outline_rounded,
      ),
      if (showPhone) ...[
        const _InformationDivider(),
        _InformationRow(
          label: context.l10n.profilePhoneShort,
          value: user?.phone ?? '',
          icon: Icons.phone_outlined,
        ),
      ],
      const _InformationDivider(),
      _InformationRow(
        label: context.l10n.emailLabel,
        value: user?.email ?? '',
        icon: Icons.mail_outline_rounded,
      ),
    ],
  );
}

final class _InformationRow extends StatelessWidget {
  const _InformationRow({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
      child: Row(
        children: [
          Container(
            width: AppMetrics.touchTarget,
            height: AppMetrics.touchTarget,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.space4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space1),
                SelectableText(
                  value.trim().isEmpty
                      ? context.l10n.profileNotProvided
                      : value.trim(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _InformationDivider extends StatelessWidget {
  const _InformationDivider();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: AppMetrics.touchTarget + AppSpacing.space4),
    child: Divider(height: 1),
  );
}

final class _InformationFrame extends StatelessWidget {
  const _InformationFrame({required this.children, this.scenic = false});
  final List<Widget> children;
  final bool scenic;
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('profileInformationFrame'),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(AppRadius.x2Large),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: .09),
          blurRadius: AppSpacing.space5,
          offset: const Offset(0, AppSpacing.space2),
        ),
      ],
    ),
    child: Stack(
      children: [
        if (scenic)
          Positioned(
            right: 0,
            bottom: 0,
            width: AppMetrics.practiceSkillMinWidth,
            height: AppMetrics.touchTarget,
            child: CustomPaint(
              painter: _InformationWave(
                Theme.of(context).colorScheme.primary.withValues(alpha: .13),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSpacing.space1,
                    height: AppSpacing.space5,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Text(
                      context.l10n.profileAccountInformation,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              ...children,
            ],
          ),
        ),
      ],
    ),
  );
}

final class _InformationWave extends CustomPainter {
  const _InformationWave(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..cubicTo(
        size.width * .5,
        size.height,
        size.width * .85,
        size.height * .5,
        size.width,
        0,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_InformationWave oldDelegate) =>
      color != oldDelegate.color;
}

final class _PersonalInformationEditor extends StatefulWidget {
  const _PersonalInformationEditor({
    required this.repository,
    required this.user,
    super.key,
  });
  final ProfileRepository repository;
  final AuthenticatedUser user;
  @override
  State<_PersonalInformationEditor> createState() =>
      _PersonalInformationEditorState();
}

final class _PersonalInformationEditorState
    extends State<_PersonalInformationEditor> {
  late final PersonalInformationCubit _cubit;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _editing = false, _leaving = false, _confirming = false;
  bool _contentReady = false;
  String? _preparedAvatarUrl;
  ImageProvider? _avatarImage;
  int _imageGeneration = 0;
  bool get _dirty =>
      _editing &&
      (_cubit.state.avatar != null ||
          _name.text.trim() != _cubit.state.user.fullName.trim() ||
          _phone.text.trim() != (_cubit.state.user.phone ?? '').trim());
  @override
  void initState() {
    super.initState();
    _cubit = PersonalInformationCubit(widget.repository, widget.user);
    unawaited(_cubit.load());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<bool> _discard() async {
    if (!_dirty) return true;
    if (_confirming) return false;
    _confirming = true;
    final l = context.l10n;
    final result = await showNexLingoDialog(
      context: context,
      title: l.profileDiscardTitle,
      message: l.profileDiscardMessage,
      primaryLabel: l.profileDiscard,
      secondaryLabel: l.profileKeepEditing,
      dialogKey: const Key('profileDiscardDialog'),
      destructive: true,
    );
    _confirming = false;
    return result == NexLingoDialogResult.primary;
  }

  void _edit() {
    if (_editing || !_cubit.state.loaded || _cubit.state.busy) return;
    _name.text = _cubit.state.user.fullName;
    _phone.text = _cubit.state.user.phone ?? '';
    setState(() => _editing = true);
  }

  Future<void> _chooseAvatar() async {
    FocusScope.of(context).unfocus();
    _edit();
    await _cubit.chooseAvatar();
  }

  Future<void> _prepareContent(AuthenticatedUser user) async {
    final generation = ++_imageGeneration;
    final url = user.avatarUrl?.trim();
    _preparedAvatarUrl = url;
    setState(() => _contentReady = false);
    ImageProvider? image;
    final uri = Uri.tryParse(url ?? '');
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty) {
      image = ResizeImage(
        CachedNetworkImageProvider(url!),
        width: (AppMetrics.setupMascot * MediaQuery.devicePixelRatioOf(context))
            .ceil(),
      );
      var failed = false;
      try {
        await precacheImage(
          image,
          context,
          onError: (_, _) => failed = true,
        ).timeout(const Duration(seconds: 5));
      } on Object {
        failed = true;
      }
      if (failed) image = null;
    }
    if (!mounted || generation != _imageGeneration) return;
    setState(() {
      _avatarImage = image;
      _contentReady = true;
    });
  }

  Widget _avatar(PersonalInformationState state) => Center(
    child: SizedBox.square(
      dimension: AppMetrics.setupMascot + AppSpacing.space4,
      child: Stack(
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.space1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: .16),
                    blurRadius: AppSpacing.space3,
                    offset: const Offset(0, AppSpacing.space1),
                  ),
                ],
              ),
              child: state.avatar == null
                  ? _avatarImage != null
                        ? ClipOval(
                            child: Image(
                              image: _avatarImage!,
                              width: AppMetrics.setupMascot,
                              height: AppMetrics.setupMascot,
                              fit: BoxFit.cover,
                              semanticLabel: context.l10n.profileAvatar,
                            ),
                          )
                        : _avatarPlaceholder()
                  : ClipOval(
                      child: Image.memory(
                        state.avatar!.bytes,
                        key: const Key('profileAvatarPreview'),
                        width: AppMetrics.setupMascot,
                        height: AppMetrics.setupMascot,
                        cacheWidth:
                            (AppMetrics.setupMascot *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        fit: BoxFit.cover,
                        semanticLabel: context.l10n.profileAvatar,
                        errorBuilder: (_, _, _) => _avatarPlaceholder(),
                      ),
                    ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: IconButton.filled(
              key: const Key('profileChooseAvatar'),
              tooltip: context.l10n.profileChangeAvatar,
              onPressed: !state.loaded || state.loading || state.busy
                  ? null
                  : _chooseAvatar,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(AppMetrics.touchTarget),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.surface,
                  width: 3,
                ),
              ),
              icon: state.selecting
                  ? SizedBox.square(
                      dimension: AppMetrics.iconSmall,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                        semanticsLabel: context.l10n.loadingLabel,
                      ),
                    )
                  : Icon(
                      Icons.photo_camera_outlined,
                      size: AppMetrics.iconSmall,
                      color: !state.loaded || state.loading || state.busy
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.onPrimary,
                    ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _avatarPlaceholder() => Container(
    width: AppMetrics.setupMascot,
    height: AppMetrics.setupMascot,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Color.alphaBlend(
        Theme.of(context).colorScheme.primary.withValues(alpha: .12),
        Theme.of(context).colorScheme.surface,
      ),
    ),
    child: Icon(
      Icons.person_outline_rounded,
      size: AppMetrics.touchTarget,
      color: Theme.of(context).colorScheme.primary,
      semanticLabel: context.l10n.profileAvatar,
    ),
  );

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<PersonalInformationCubit, PersonalInformationState>(
    bloc: _cubit,
    listener: (context, state) {
      if (state.loaded && !state.busy && state.failure == null) {
        if (!_contentReady ||
            _preparedAvatarUrl != state.user.avatarUrl?.trim()) {
          unawaited(_prepareContent(state.user));
        }
        context.read<SessionBloc>().add(SessionUserUpdated(state.user));
      }
      if (state.saved) {
        setState(() => _editing = false);
        AppNotification.showSuccess(message: context.l10n.profileSaved);
      }
    },
    builder: (context, state) => PopScope(
      canPop: _leaving || (!state.busy && !_dirty),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || state.busy || _leaving) return;
        if (await _discard() && mounted) {
          setState(() => _leaving = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (context.canPop()) {
              Navigator.of(context).maybePop();
            } else {
              context.go(AppRoutes.profile);
            }
          });
        }
      },
      child: AppErrorFeedback(
        message: state.failure == null
            ? null
            : state.failure?.cause == ProfileUpdateIssue.phoneAlreadyExists
            ? context.l10n.authPhoneExists
            : state.failure?.cause == ProfileUpdateIssue.imageTooLarge
            ? context.l10n.profileImageTooLarge
            : state.failure?.cause == ProfileUpdateIssue.invalidImage
            ? context.l10n.profileImageInvalid
            : state.failure?.cause == ProfileUpdateIssue.imageSelectionFailed
            ? context.l10n.profileImageSelectionFailed
            : state.failure?.cause == ProfileUpdateIssue.imagePickerUnavailable
            ? context.l10n.profileImagePickerUnavailable
            : state.failure?.cause == ProfileUpdateIssue.photoPermissionDenied
            ? context.l10n.profilePhotoPermissionDenied
            : state.failure?.cause == ProfileUpdateIssue.photoPermissionBlocked
            ? context.l10n.profilePhotoPermissionBlocked
            : (_editing
                  ? context.l10n.profileSaveFailed
                  : context.l10n.profileLoadFailed),
        errorIdentity: state.failure,
        child: _InformationScaffold(
          fullBody: state.loading || !state.loaded || !_contentReady,
          editAction: IconButton(
            key: const Key('profileEditButton'),
            tooltip: context.l10n.profileEdit,
            onPressed:
                !state.loaded ||
                    !_contentReady ||
                    state.loading ||
                    state.busy ||
                    _editing
                ? null
                : _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          child: state.loading || (state.loaded && !_contentReady)
              ? AppLoadingIndicator(
                  key: const Key('profileInformationLoading'),
                  label: context.l10n.loadingLabel,
                )
              : !state.loaded
              ? TextButton.icon(
                  key: const Key('profileInformationRetry'),
                  onPressed: _cubit.load,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.tryAgain),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _avatar(state),
                    const SizedBox(height: AppSpacing.space5),
                    if (!_editing) ...[
                      _InformationSummary(
                        user: state.user,
                        showPhone: state.loaded,
                      ),
                      const SizedBox(height: AppSpacing.space4),
                    ] else
                      Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _InformationFrame(
                              children: [
                                ExcludeSemantics(
                                  child: Text(
                                    context.l10n.fullNameLabel,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space2),
                                Semantics(
                                  label: context.l10n.fullNameLabel,
                                  child: TextFormField(
                                    key: const Key('profileNameInput'),
                                    controller: _name,
                                    enabled: !state.busy,
                                    decoration: _informationDecoration(
                                      context,
                                      icon: Icons.badge_outlined,
                                    ),
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    onChanged: (_) => setState(() {}),
                                    onTapOutside: (_) => FocusManager
                                        .instance
                                        .primaryFocus
                                        ?.unfocus(),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty
                                        ? context.l10n.profileNameRequired
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space4),
                                ExcludeSemantics(
                                  child: Text(
                                    context.l10n.profilePhone,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space2),
                                Semantics(
                                  label: context.l10n.profilePhone,
                                  child: TextFormField(
                                    key: const Key('profilePhoneInput'),
                                    controller: _phone,
                                    enabled: !state.busy,
                                    decoration: _informationDecoration(
                                      context,
                                      icon: Icons.phone_outlined,
                                    ),
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.done,
                                    onChanged: (_) => setState(() {}),
                                    onFieldSubmitted: (_) =>
                                        FocusScope.of(context).unfocus(),
                                    onTapOutside: (_) => FocusManager
                                        .instance
                                        .primaryFocus
                                        ?.unfocus(),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space4),
                                _InformationField(
                                  label: context.l10n.emailLabel,
                                  value: state.user.email,
                                  icon: Icons.alternate_email_rounded,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.space5),
                            FilledButton(
                              key: const Key('profileSaveButton'),
                              onPressed: state.busy || !_dirty
                                  ? null
                                  : () {
                                      if (_form.currentState!.validate()) {
                                        FocusScope.of(context).unfocus();
                                        unawaited(
                                          _cubit.save(_name.text, _phone.text),
                                        );
                                      }
                                    },
                              child: NexLingoButtonContent(
                                loading: state.saving,
                                loadingLabel: context.l10n.loadingLabel,
                                color: Theme.of(context).colorScheme.primary,
                                child: Text(context.l10n.profileSave),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space2),
                            OutlinedButton(
                              key: const Key('profileCancelButton'),
                              onPressed: state.busy
                                  ? null
                                  : () async {
                                      if (await _discard() && mounted) {
                                        _cubit.discardAvatar();
                                        setState(() => _editing = false);
                                      }
                                    },
                              child: Text(context.l10n.profileCancel),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    ),
  );
}
