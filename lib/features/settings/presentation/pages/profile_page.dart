import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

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
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 30),
                const CircleAvatar(
                  radius: 45,
                  child: Icon(Icons.person, size: 50),
                ),
                const SizedBox(height: 20),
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
                const SizedBox(height: 40),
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
                  onPressed: () {
                    _confirmLogout(context);
                  },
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

                context.read<AuthBloc>().add(AuthLogoutRequested());
              },
              child: const Text("Sair"),
            ),
          ],
        );
      },
    );
  }
}
