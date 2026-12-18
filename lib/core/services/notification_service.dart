import "package:shared_preferences/shared_preferences.dart";

/// Persiste a preferência de notificações por dispositivo.
/// O agendamento de notificações locais requer configuração nativa adicional.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _enabledKey = "notifications_enabled";

  Future<bool> areEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_enabledKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
  }
}
