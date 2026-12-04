import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// Hero H1 treatment. The last word, and its underline, use [BrandColors.accent].
///
/// A one-word title is that word. The rest of the line keeps [style].
class AccentTitle extends StatelessWidget {
  const AccentTitle({
    super.key,
    required this.text,
    required this.style,
    this.maxLines = 1,
    this.textAlign,
    this.overflow = TextOverflow.ellipsis,
    this.textKey,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final TextAlign? textAlign;
  final TextOverflow overflow;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final parts = trimmed.split(RegExp(r'\s+'));
    final mark = style.copyWith(
      color: BrandColors.accent,
      decoration: TextDecoration.underline,
      decorationColor: BrandColors.accent,
      decorationThickness: 2,
    );
    if (parts.length <= 1) {
      return Text(
        trimmed,
        key: textKey,
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
        style: mark,
      );
    }
    final lead = parts.sublist(0, parts.length - 1).join(' ');
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '$lead '),
          TextSpan(text: parts.last, style: mark),
        ],
      ),
      key: textKey,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
}
