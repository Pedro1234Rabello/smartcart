import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:image_picker/image_picker.dart";

import "../../../../core/widgets/foto_perfil_widget.dart";
import "../../../auth/presentation/bloc/auth_bloc.dart";
import "../../../auth/presentation/bloc/auth_event.dart";
import "../../../auth/presentation/bloc/auth_state.dart";
import "settings_page.dart";

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage,
      listener: (context, state) {
        final message = state.errorMessage ?? state.successMessage;
        if (message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: state.errorMessage == null
                  ? Colors.green
                  : Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state.user;
          return Scaffold(
            appBar: AppBar(title: const Text("Meu perfil")),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: () => _showPhotoOptions(context),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          const FotoPerfilWidget(radius: 76),
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 19),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name.isNotEmpty == true ? user!.name : "Usuário",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(user?.email ?? "", textAlign: TextAlign.center),
                  const SizedBox(height: 26),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: const Text("Editar nome"),
                          subtitle: Text(user?.name ?? ""),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _editName(context, user?.name ?? ""),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: const Text("Alterar senha"),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _changePassword(context),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.settings_outlined),
                          title: const Text("Configurações"),
                          subtitle: const Text("Tema e notificações"),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsPage()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(Icons.logout),
                    label: const Text("Sair da conta"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _editName(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Editar nome"),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: "Nome de exibição"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Cancelar")),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text("Salvar"),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || !context.mounted) return;
    context.read<AuthBloc>().add(AuthDisplayNameUpdateRequested(name));
  }

  Future<void> _changePassword(BuildContext context) async {
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Alterar senha"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: "Senha atual")),
              const SizedBox(height: 12),
              TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: "Nova senha")),
              const SizedBox(height: 12),
              TextField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: "Confirmar nova senha")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Cancelar")),
          FilledButton(
            onPressed: () {
              if (next.text.length < 6 || next.text != confirm.text) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text("Confira a confirmação e use ao menos 6 caracteres.")),
                );
                return;
              }
              Navigator.pop(dialogContext, [current.text, next.text]);
            },
            child: const Text("Alterar"),
          ),
        ],
      ),
    );
    current.dispose();
    next.dispose();
    confirm.dispose();
    if (result == null || !context.mounted) return;
    context.read<AuthBloc>().add(AuthPasswordChangeRequested(
      currentPassword: result[0],
      newPassword: result[1],
    ));
  }

  void _showPhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text("Tirar foto"),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text("Escolher da galeria"),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (image == null || !context.mounted) return;
      final extension = image.name.split(".").last.toLowerCase();
      final contentType = extension == "png" ? "image/png" : "image/jpeg";
      context.read<AuthBloc>().add(AuthProfilePhotoUpdateRequested(
        photoBytes: await image.readAsBytes(),
        photoContentType: contentType,
      ));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Não foi possível selecionar a imagem.")),
      );
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Sair da conta?"),
        content: const Text("Tem certeza de que deseja sair do Smartcart?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Cancelar")),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            child: const Text("Sair"),
          ),
        ],
      ),
    );
  }
}
