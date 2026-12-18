import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

class SettingsLocalDataSource {
  static const String _themeKey = "theme_mode";
  static const String _notificationsKey = "notifications_enabled";

  Future<ThemeMode> getThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_themeKey);

    return switch (value) {
      "light" => ThemeMode.light,
      "dark" => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<bool> getNotificationsEnabled() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getBool(_notificationsKey) ?? true;
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final preferences = await SharedPreferences.getInstance();

    final value = switch (themeMode) {
      ThemeMode.light => "light",
      ThemeMode.dark => "dark",
      ThemeMode.system => "system",
    };

    await preferences.setString(_themeKey, value);
  }

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(_notificationsKey, enabled);
  }
}
