import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:image_picker/image_picker.dart";

import "../../../../core/widgets/foto_perfil_widget.dart";
import "../../../auth/presentation/bloc/auth_bloc.dart";
import "../../../auth/presentation/bloc/auth_event.dart";
import "../../../auth/presentation/bloc/auth_state.dart";

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;

        return Scaffold(
          appBar: AppBar(title: const Text("Meu perfil"), centerTitle: true),
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 2),

                // Foto de perfil com opção de alteração
                Center(
                  child: GestureDetector(
                    onTap: () => _mostrarOpcoesFoto(context),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        const FotoPerfilWidget(radius: 80),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: TextButton.icon(
                    onPressed: () => _mostrarOpcoesFoto(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text("Alterar foto de perfil"),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  user?.name.isNotEmpty == true ? user!.name : "Usuário",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 8),

                Text(
                  user?.email ?? "",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                if (state.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],

                const SizedBox(height: 30),

                const Divider(),

                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text("Nome"),
                  subtitle: Text(user?.name ?? ""),
                ),

                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text("E-mail"),
                  subtitle: Text(user?.email ?? ""),
                ),

                const Spacer(),

                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text("Sair da conta"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // Menu com câmera e galeria
  void _mostrarOpcoesFoto(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Alterar foto de perfil",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text("Tirar foto"),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _selecionarFoto(context, ImageSource.camera);
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text("Escolher da galeria"),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _selecionarFoto(context, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Seleciona a imagem e envia para o AuthBloc
  Future<void> _selecionarFoto(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();

      final imagem = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (imagem == null) return;

      final bytes = await imagem.readAsBytes();

      final extensao = imagem.path.split(".").last.toLowerCase();

      String contentType;

      switch (extensao) {
        case "png":
          contentType = "image/png";
          break;
        case "webp":
          contentType = "image/webp";
          break;
        case "heic":
          contentType = "image/heic";
          break;
        default:
          contentType = "image/jpeg";
      }

      if (!context.mounted) return;

      context.read<AuthBloc>().add(
        AuthProfilePhotoUpdateRequested(
          photoBytes: bytes,
          photoContentType: contentType,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Não foi possível selecionar a imagem.")),
      );
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Sair da conta?"),
          content: const Text("Tem certeza de que deseja sair do Smartcart?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                context.read<AuthBloc>().add(const AuthLogoutRequested());
              },
              child: const Text("Sair"),
            ),
          ],
        );
      },
    );
  }
}
