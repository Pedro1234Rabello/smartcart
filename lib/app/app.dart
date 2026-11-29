import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "../features/auth/data/repositories/auth_repository_impl.dart";
import "../features/auth/domain/repositories/auth_repository.dart";
import "../features/auth/presentation/bloc/auth_bloc.dart";
import "../features/auth/presentation/bloc/auth_event.dart";
import "../features/auth/presentation/bloc/auth_state.dart";
import "../features/auth/presentation/pages/login_page.dart";
import "../features/auth/presentation/pages/register_page.dart";
import "../features/dashboard/presentation/pages/dashboard_page.dart";
import "../features/settings/presentation/pages/profile_page.dart";
import "theme/app_theme.dart";

class SmartcartApp extends StatelessWidget {
  const SmartcartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AuthRepository>(
      create: (_) => AuthRepositoryImpl(),
      child: BlocProvider(
        create: (context) =>
            AuthBloc(authRepository: context.read<AuthRepository>())
              ..add(AuthStarted()),
        child: MaterialApp(
          title: "Smartcart",
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          routes: {"/register": (_) => const RegisterPage()},
          home: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.initial:
          case AuthStatus.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );

          case AuthStatus.authenticated:
            return const MainNavigation();

          case AuthStatus.unauthenticated:
          case AuthStatus.failure:
            return const LoginPage();
        }
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    DashboardPage(),
    PlaceholderPage(title: "Listas"),
    PlaceholderPage(title: "Produtos"),
    PlaceholderPage(title: "Histórico"),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final photoUrl = authState.user?.photoUrl;

        Widget fotoPerfil({double size = 35}) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: selectedIndex == 4 ? 2 : 1,
              ),
            ),
            child: ClipOval(
              child: photoUrl != null && photoUrl.isNotEmpty
                  ? Image.network(
                      photoUrl,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.person, size: size * 0.80);
                      },
                    )
                  : Icon(Icons.person_outline, size: size * 0.80),
            ),
          );
        }

        final destinations = [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 30),
            selectedIcon: Icon(Icons.home, size: 30),
            label: "Início",
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined, size: 30),
            selectedIcon: Icon(Icons.shopping_cart, size: 30),
            label: "Listas",
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined, size: 30),
            selectedIcon: Icon(Icons.inventory_2, size: 30),
            label: "Produtos",
          ),
          const NavigationDestination(
            icon: Icon(Icons.history, size: 30),
            label: "Histórico",
          ),
          NavigationDestination(
            icon: fotoPerfil(),
            selectedIcon: fotoPerfil(),
            label: "Perfil",
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 800) {
              return Scaffold(
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: (index) {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      labelType: NavigationRailLabelType.all,
                      destinations: destinations.map((item) {
                        return NavigationRailDestination(
                          icon: item.icon,
                          selectedIcon: item.selectedIcon ?? item.icon,
                          label: Text(item.label),
                        );
                      }).toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[selectedIndex]),
                  ],
                ),
              );
            }

            return Scaffold(
              body: pages[selectedIndex],
              bottomNavigationBar: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                destinations: destinations,
              ),
            );
          },
        );
      },
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
