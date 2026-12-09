import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';

/// Fixed root toolbar, outside the identity/content scroll viewport.
final class ProfileToolbar extends StatelessWidget {
  const ProfileToolbar({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                context.l10n.profileNavigationTab,
                style: theme.textTheme.displayMedium,
              ),
            ),
          ),
          IconButton(
            key: const Key('profileSettings'),
            tooltip: context.l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined, size: 28),
          ),
        ],
      ),
    );
  }
}

/// Content-sized identity over static scenery, with the verified user avatar.
final class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.name,
    required this.email,
    this.avatarUrl,
    super.key,
  });
  final String name, email;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: AppMetrics.setupMascot,
          child: ExcludeSemantics(
            child: CustomPaint(painter: _MountainBackdrop(colors)),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.surface,
                  colors.surface.withValues(alpha: .9),
                  colors.surface.withValues(alpha: .08),
                ],
                stops: const [0, .35, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space5,
            AppSpacing.space3,
            AppSpacing.space5,
            AppSpacing.space6,
          ),
          child: Row(
            key: const Key('profileIdentity'),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space1),
                  child: AppAvatar(
                    key: const Key('profileIdentityAvatar'),
                    url: avatarUrl,
                    size: AppMetrics.homeAvatarSize,
                    semanticLabel: context.l10n.profileAvatar,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name.isNotEmpty
                          ? name
                          : (email.isNotEmpty
                                ? email
                                : context.l10n.profileTab),
                      key: const Key('profileDisplayName'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (name.isNotEmpty && email.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        email,
                        key: const Key('profileIdentityEmail'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: AppSpacing.space4,
          child: CustomPaint(painter: _HeaderWave(colors.surface)),
        ),
      ],
    );
  }
}

/// Normalized, fixed paths keep this shallow landscape cheap to paint at any width.
final class _MountainBackdrop extends CustomPainter {
  const _MountainBackdrop(this.colors);
  final ColorScheme colors;
  static const _ridges = [
    [
      Offset(0, .78),
      Offset(.13, .7),
      Offset(.23, .73),
      Offset(.36, .58),
      Offset(.45, .61),
      Offset(.52, .49),
      Offset(.61, .54),
      Offset(.72, .39),
      Offset(.78, .44),
      Offset(.86, .3),
      Offset(.94, .4),
      Offset(1, .36),
    ],
    [
      Offset(0, .88),
      Offset(.2, .81),
      Offset(.3, .68),
      Offset(.38, .75),
      Offset(.49, .62),
      Offset(.57, .69),
      Offset(.69, .56),
      Offset(.75, .43),
      Offset(.81, .47),
      Offset(.9, .21),
      Offset(.94, .27),
      Offset(1, .32),
    ],
    [
      Offset(0, .97),
      Offset(.21, .86),
      Offset(.34, .77),
      Offset(.49, .89),
      Offset(.59, .75),
      Offset(.66, .78),
      Offset(.79, .61),
      Offset(.86, .64),
      Offset(.94, .49),
      Offset(1, .44),
    ],
    [
      Offset(0, 1),
      Offset(.36, .93),
      Offset(.53, .84),
      Offset(.67, .93),
      Offset(.78, .8),
      Offset(.86, .83),
      Offset(.92, .69),
      Offset(1, .63),
    ],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < _ridges.length; i++) {
      final path = Path()..moveTo(0, size.height);
      for (final point in _ridges[i]) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      paint.color = Color.lerp(
        colors.primaryContainer,
        colors.primary,
        .12 + i * .16,
      )!;
      canvas.drawPath(path, paint);
    }
    paint.color = Color.lerp(colors.primary, colors.onSurface, .32)!;
    for (final (x, y, height) in [
      (.86, .8, .22),
      (.91, .84, .28),
      (.97, .77, .3),
      (1.0, .9, .2),
    ]) {
      final tree = Path();
      for (var tier = 0; tier < 4; tier++) {
        final top = (y - height + tier * height * .19) * size.height;
        final half = height * size.height * (.16 + tier * .06);
        tree
          ..moveTo(x * size.width, top)
          ..lineTo(x * size.width - half, top + height * size.height * .4)
          ..lineTo(x * size.width + half, top + height * size.height * .4)
          ..close();
      }
      canvas.drawPath(tree, paint);
    }
  }

  @override
  bool shouldRepaint(_MountainBackdrop oldDelegate) =>
      colors != oldDelegate.colors;
}

final class _HeaderWave extends CustomPainter {
  const _HeaderWave(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, h * .2)
      ..cubicTo(w * .3, h * 2, w * .6, -h, w, h * .7)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeaderWave oldDelegate) => color != oldDelegate.color;
}
