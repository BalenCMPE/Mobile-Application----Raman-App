import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Arabic text in a clear font, with room for the vowel marks.
class ZhikrText extends StatelessWidget {
  final String text;
  final double size;
  final TextAlign align;

  const ZhikrText(
    this.text, {
    super.key,
    this.size = 22,
    this.align = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      style: TextStyle(
        fontFamily: AppTheme.zhikrFont,
        fontSize: size,
        height: 1.8,
      ),
    );
  }
}
