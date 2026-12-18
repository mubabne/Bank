import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AppLanguage {
  english('en', 'English', 'EN'),
  mongolian('mn', 'Монгол', 'МН');

  const AppLanguage(this.code, this.nativeName, this.shortName);

  final String code;
  final String nativeName;
  final String shortName;

  Locale get locale => Locale(code);

  AppLanguage get other =>
      this == AppLanguage.english ? AppLanguage.mongolian : AppLanguage.english;

  static AppLanguage? fromCode(Object? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }
}

class LanguageController extends ValueNotifier<AppLanguage> {
  LanguageController._() : super(_systemLanguage());

  static final instance = LanguageController._();

  static const metadataKey = 'language';

  static AppLanguage _systemLanguage() =>
      PlatformDispatcher.instance.locale.languageCode == 'mn'
      ? AppLanguage.mongolian
      : AppLanguage.english;

  void applyUserPreference(User? user) {
    final saved = AppLanguage.fromCode(user?.userMetadata?[metadataKey]);
    if (saved != null) value = saved;
  }

  Future<void> select(AppLanguage language) async {
    value = language;
    final auth = Supabase.instance.client.auth;
    if (auth.currentUser == null) return;
    try {
      await auth.updateUser(
        UserAttributes(data: {metadataKey: language.code}),
      );
    } catch (error) {
      debugPrint('Saving language failed: $error');
    }
  }
}
