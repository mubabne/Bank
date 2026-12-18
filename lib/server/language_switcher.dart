import 'dart:async';

import 'package:flutter/material.dart';

import 'language_controller.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageController.instance,
      builder: (context, language, _) => SegmentedButton<AppLanguage>(
        key: const Key('languageSwitcher'),
        showSelectedIcon: false,
        style: compact
            ? const ButtonStyle(visualDensity: VisualDensity.compact)
            : null,
        segments: [
          for (final option in AppLanguage.values)
            ButtonSegment(
              value: option,
              label: Text(compact ? option.shortName : option.nativeName),
            ),
        ],
        selected: {language},
        onSelectionChanged: (selection) =>
            unawaited(LanguageController.instance.select(selection.first)),
      ),
    );
  }
}
