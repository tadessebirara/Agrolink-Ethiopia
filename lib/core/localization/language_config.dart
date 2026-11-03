enum AppLanguage { english, amharic }

class LanguageConfig {
  LanguageConfig._();

  static const Map<AppLanguage, String> languageNames = {
    AppLanguage.english: 'English',
    AppLanguage.amharic: 'አማርኛ',
  };

  static const Map<AppLanguage, String> languageCodes = {
    AppLanguage.english: 'en',
    AppLanguage.amharic: 'am',
  };
}
