import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';

final class FlashcardView extends StatefulWidget {
  const FlashcardView({
    required this.word,
    required this.revealed,
    required this.onReveal,
    this.definition,
    this.ipa,
    this.partsOfSpeech = const [],
    this.imageUrl,
    this.showImage = true,
    this.revealRequest = 0,
    this.contextContent = const <Widget>[],
    this.audioActions = const <Widget>[],
    super.key,
  });

  final String word;
  // Session acknowledgement is independent of the visible face.
  final bool revealed;
  final int revealRequest;
  final VoidCallback? onReveal;
  final String? definition;
  final String? ipa;
  final List<String> partsOfSpeech;
  final String? imageUrl;
  final bool showImage;
  final List<Widget> contextContent;
  final List<Widget> audioActions;

  @override
  State<FlashcardView> createState() => _FlashcardViewState();
}

final class _FlashcardViewState extends State<FlashcardView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip;
  final _frontScroll = ScrollController(keepScrollOffset: false);
  final _backScroll = ScrollController(keepScrollOffset: false);
  late bool _reportedReveal;
  bool _backRequested = false;
  bool _reducedMotion = false;

  bool get _canFlip =>
      widget.onReveal != null || widget.revealed || _reportedReveal;

  @override
  void initState() {
    super.initState();
    _reportedReveal = widget.revealed;
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) _flip.value = _backRequested ? 1 : 0;
  }

  @override
  void didUpdateWidget(FlashcardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word != widget.word) {
      _backRequested = false;
      _reportedReveal = widget.revealed;
      _flip.value = 0;
      if (_frontScroll.hasClients) _frontScroll.jumpTo(0);
      if (_backScroll.hasClients) _backScroll.jumpTo(0);
    } else if (oldWidget.revealRequest != widget.revealRequest &&
        !_backRequested) {
      _reportedReveal = _reportedReveal || widget.revealed;
      _toggle();
    }
  }

  void _toggle() {
    if (!_canFlip) return;
    _backRequested = !_backRequested;
    if (_backRequested && !_reportedReveal) {
      _reportedReveal = true;
      widget.onReveal?.call();
    }
    if (_reducedMotion) {
      _flip.value = _backRequested ? 1 : 0;
    } else if (_backRequested) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    _frontScroll.dispose();
    _backScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final front = _face(
      key: 'vocabFlashcardFront',
      centered: true,
      children: [
        if (widget.showImage)
          ExcludeSemantics(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: VocabularyImage(
                  url: widget.imageUrl?.trim().isNotEmpty == true
                      ? widget.imageUrl
                      : null,
                  radius: AppRadius.large,
                  placeholderColor: theme.colorScheme.surfaceContainer,
                ),
              ),
            ),
          ),
        if (widget.showImage) const SizedBox(height: AppSpacing.space5),
        _word(context, centered: true),
        VocabularyWordTypes(
          partsOfSpeech: widget.partsOfSpeech,
          textAlign: TextAlign.center,
        ),
        if (widget.ipa?.trim().isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            widget.ipa!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ],
        if (widget.audioActions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: widget.audioActions,
          ),
        ],
      ],
    );
    final back = _face(
      key: 'vocabFlashcardBack',
      children: [
        _word(context),
        VocabularyWordTypes(partsOfSpeech: widget.partsOfSpeech),
        if (widget.ipa?.trim().isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(widget.ipa!, style: theme.textTheme.bodyLarge),
        ],
        if (widget.audioActions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: widget.audioActions,
          ),
        ],
        const SizedBox(height: AppSpacing.space3),
        Text(
          widget.definition?.trim().isNotEmpty == true
              ? widget.definition!
              : context.l10n.vocabNoDefinition,
          key: const Key('vocabRevealedMeaning'),
          style: theme.textTheme.titleMedium,
        ),
        if (widget.contextContent.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space4),
          ...widget.contextContent,
        ],
      ],
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.x2Large),
      side: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    return RepaintBoundary(
      child: SizedBox(
        // A stable viewport avoids moving the rating controls during a flip.
        height: (MediaQuery.sizeOf(context).height * .36).clamp(250, 320),
        child: AnimatedBuilder(
          animation: _flip,
          builder: (context, _) {
            final backVisible = _flip.value >= .5;
            final angle = math.pi * (_flip.value - (backVisible ? 1 : 0));
            return Semantics(
              liveRegion: backVisible,
              container: true,
              explicitChildNodes: true,
              button: true,
              label: backVisible
                  ? context.l10n.vocabFlipBackSemantics
                  : context.l10n.vocabFlipFrontSemantics,
              onTap: _canFlip ? _toggle : null,
              child: Transform(
                key: const Key('vocabFlipTransform'),
                alignment: Alignment.center,
                transform: Matrix4.rotationY(angle),
                child: Material(
                  color: theme.colorScheme.surface,
                  shape: shape,
                  child: InkWell(
                    key: const Key('vocabReveal'),
                    customBorder: shape,
                    excludeFromSemantics: true,
                    onTap: _canFlip ? _toggle : null,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Offstage(offstage: backVisible, child: front),
                        Offstage(offstage: !backVisible, child: back),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _word(BuildContext context, {bool centered = false}) => Semantics(
    header: true,
    child: Text(
      widget.word,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  );

  Widget _hint(BuildContext context, String text) => ExcludeSemantics(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _face({
    required String key,
    required List<Widget> children,
    bool centered = false,
  }) => Padding(
    padding: const EdgeInsets.all(AppSpacing.space4),
    child: Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: PageStorageKey(key),
              controller: centered ? _frontScroll : _backScroll,
              primary: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: centered
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        _hint(context, context.l10n.vocabFlipHint),
      ],
    ),
  );
}
