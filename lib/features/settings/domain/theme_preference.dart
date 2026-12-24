enum ThemePreference {
  system,
  light,
  dark;

  static ThemePreference fromName(String value) {
    return ThemePreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => ThemePreference.system,
    );
  }
}
