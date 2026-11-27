import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'tutor_appearance.dart';

MarkdownStyleSheet tutorMarkdownStyle(ThemeData theme) {
  final colors = theme.colorScheme, type = theme.textTheme;
  final body = type.bodyLarge?.copyWith(color: colors.onSurface, height: 1.5);
  return MarkdownStyleSheet.fromTheme(theme).copyWith(
    p: body,
    strong: const TextStyle(fontWeight: FontWeight.w700),
    h1: type.titleLarge?.copyWith(color: colors.onSurface),
    h2: type.titleMedium?.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w700,
    ),
    h3: type.titleSmall?.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w700,
    ),
    a: TextStyle(color: colors.primary, decoration: TextDecoration.underline),
    listBullet: body?.copyWith(color: colors.primary),
    listIndent: 22,
    blockSpacing: 10,
    blockquote: body,
    blockquoteDecoration: BoxDecoration(
      color: colors.tutorWash,
      border: BorderDirectional(
        start: BorderSide(color: colors.primary, width: 3),
      ),
    ),
    blockquotePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    code: type.bodySmall?.copyWith(
      fontFamily: 'monospace',
      color: colors.onSurface,
      backgroundColor: colors.surfaceContainerLow,
    ),
    codeblockDecoration: BoxDecoration(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.small),
    ),
    tableHead: type.labelLarge?.copyWith(color: colors.onSurface),
    tableBody: type.bodyMedium?.copyWith(color: colors.onSurface),
    tableBorder: TableBorder.all(color: colors.tutorEdge),
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
  );
}
