import "package:flutter/material.dart";

import "../../../../app/theme/app_theme_controller.dart";
import "../../../../core/services/notification_service.dart";

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled = await NotificationService.instance.areEnabled();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _loading = false;
    });
  }

  Future<void> _setNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await NotificationService.instance.setEnabled(value);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = AppThemeController.instance.themeMode;
    return Scaffold(
      appBar: AppBar(title: const Text("Configurações")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text("Aparência", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    groupValue: themeMode,
                    title: const Text("Padrão do sistema"),
                    secondary: const Icon(Icons.settings_suggest_outlined),
                    onChanged: (value) {
                      if (value != null) AppThemeController.instance.setThemeMode(value);
                    },
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    groupValue: themeMode,
                    title: const Text("Claro"),
                    secondary: const Icon(Icons.light_mode_outlined),
                    onChanged: (value) {
                      if (value != null) AppThemeController.instance.setThemeMode(value);
                    },
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    groupValue: themeMode,
                    title: const Text("Escuro"),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    onChanged: (value) {
                      if (value != null) AppThemeController.instance.setThemeMode(value);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text("Notificações", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: _notificationsEnabled,
              onChanged: _loading ? null : _setNotifications,
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text("Ativar notificações"),
              subtitle: const Text("Preferência salva neste dispositivo."),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Observação: o armazenamento da preferência está implementado. "
            "O agendamento de notificações locais em segundo plano ainda depende "
            "da integração nativa do Android.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
