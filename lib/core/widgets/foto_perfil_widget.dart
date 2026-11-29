import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../../../features/auth/presentation/bloc/auth_bloc.dart";
import "../../../features/auth/presentation/bloc/auth_state.dart";

class FotoPerfilWidget extends StatelessWidget {
  final double radius;
  final Color backgroundColor;

  const FotoPerfilWidget({
    super.key,
    this.radius = 25,
    this.backgroundColor = const Color(0xFFE7F5EC),
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final photoUrl = state.user?.photoUrl;

        return CircleAvatar(
          radius: radius,
          backgroundColor: backgroundColor,
          backgroundImage: photoUrl != null && photoUrl.isNotEmpty
              ? NetworkImage(photoUrl)
              : null,
          child: photoUrl == null || photoUrl.isEmpty
              ? Icon(
                  Icons.person_outline,
                  size: radius * 1.2,
                  color: const Color(0xFF168653),
                )
              : null,
        );
      },
    );
  }
}
