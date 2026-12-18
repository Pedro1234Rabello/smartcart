import "package:flutter/material.dart";

abstract class SettingsRepository {
  Future<ThemeMode> getThemeMode();

  Future<bool> getNotificationsEnabled();

  Future<void> saveThemeMode(ThemeMode themeMode);

  Future<void> saveNotificationsEnabled(bool enabled);
}
