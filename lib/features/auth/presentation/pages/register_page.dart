import "dart:typed_data";

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:image_picker/image_picker.dart";

import "../bloc/auth_bloc.dart";
import "../bloc/auth_event.dart";
import "../bloc/auth_state.dart";

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  Uint8List? _photoBytes;
  String? _photoContentType;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isPickingImage = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      final extension = image.name.split(".").last.toLowerCase();

      String contentType;

      switch (extension) {
        case "png":
          contentType = "image/png";
          break;
        case "webp":
          contentType = "image/webp";
          break;
        default:
          contentType = "image/jpeg";
      }

      if (!mounted) return;

      setState(() {
        _photoBytes = bytes;
        _photoContentType = contentType;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Não foi possível selecionar a imagem."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Foto de perfil",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: Color(0xFF168653),
                  ),
                  title: const Text("Escolher da galeria"),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF168653),
                  ),
                  title: const Text("Tirar uma foto"),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);
                    _pickImage(ImageSource.camera);
                  },
                ),
                if (_photoBytes != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    title: const Text("Remover foto"),
                    onTap: () {
                      Navigator.pop(bottomSheetContext);

                      setState(() {
                        _photoBytes = null;
                        _photoContentType = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        photoBytes: _photoBytes,
        photoContentType: _photoContentType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? "Erro ao criar conta."),
                backgroundColor: Colors.red,
              ),
            );
          }

          if (state.status == AuthStatus.authenticated) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.loading;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 750;

              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF62D1B5), Color(0xFF65B9D8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: isDesktop
                          ? Row(
                              children: [
                                Expanded(child: _welcomePanel()),
                                Expanded(child: _registerCard(isLoading)),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _welcomePanel(),
                                const SizedBox(height: 1),
                                _registerCard(isLoading),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _welcomePanel() {
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            color: Colors.white,
            size: 75,
          ),
          const SizedBox(height: 4),
          const Text(
            "Crie sua conta!",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            "Comece a organizar suas compras "
            "com o Smartcart.",
            style: TextStyle(color: Colors.white, fontSize: 12, height: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _profilePhoto() {
    return Column(
      children: [
        GestureDetector(
          onTap: _isPickingImage ? null : _showPhotoOptions,
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 43,
                backgroundColor: const Color(0xFFE7F5EC),
                backgroundImage: _photoBytes != null
                    ? MemoryImage(_photoBytes!)
                    : null,
                child: _photoBytes == null
                    ? const Icon(
                        Icons.person_outline,
                        color: Color(0xFF168653),
                        size: 45,
                      )
                    : null,
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: Color(0xFF168653),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        TextButton(
          onPressed: _isPickingImage ? null : _showPhotoOptions,
          child: Text(
            _isPickingImage
                ? "Carregando imagem..."
                : _photoBytes == null
                ? "Adicionar foto de perfil"
                : "Alterar foto",
            style: const TextStyle(
              color: Color(0xFF168653),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _registerCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Criar conta",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202B25),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              "Preencha os dados para começar",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF758078)),
            ),
            const SizedBox(height: 9),

            _profilePhoto(),

            _field(
              label: "Nome completo",
              hint: "Digite seu nome",
              icon: Icons.person_outline,
              controller: _nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Informe seu nome.";
                }
                return null;
              },
            ),

            const SizedBox(height: 7),

            _field(
              label: "E-mail",
              hint: "Digite seu e-mail",
              icon: Icons.email_outlined,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null ||
                    !RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
                        .hasMatch(value.trim())) {
                  return "Digite um e-mail válido.";
                }
                return null;
              },
            ),

            const SizedBox(height: 7),

            _field(
              label: "Senha",
              hint: "Crie uma senha",
              icon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return "A senha deve ter pelo menos 6 caracteres.";
                }
                return null;
              },
            ),

            const SizedBox(height: 7),

            _field(
              label: "Confirmar senha",
              hint: "Digite a senha novamente",
              icon: Icons.lock_outline,
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              validator: (value) {
                if (value != _passwordController.text) {
                  return "As senhas não coincidem.";
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            SizedBox(
              height: 53,
              child: ElevatedButton(
                onPressed: isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF168653),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "CRIAR CONTA",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(
                  child: Text(
                    "Já tem uma conta?",
                    style: TextStyle(color: Color(0xFF758078), fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Entrar",
                    style: TextStyle(
                      color: Color(0xFF168653),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF202B25),
          ),
        ),
        const SizedBox(height: 3),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF168653)),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF3F6F4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF168653),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
