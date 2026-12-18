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

import "../features/products/data/repositories/products_repository_impl.dart";
import "../features/products/domain/repositories/products_repository.dart";
import "../features/products/presentation/bloc/products_bloc.dart";
import "../features/products/presentation/bloc/products_event.dart";
import "../features/products/presentation/bloc/products_state.dart";
import "../features/products/presentation/pages/products_page.dart";

import "../features/settings/presentation/pages/profile_page.dart";
import "../features/shopping_lists/presentation/pages/shopping_lists_page.dart";

import "theme/app_theme.dart";
import "theme/app_theme_controller.dart";
import "../features/history/presentation/pages/history_page.dart";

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
        child: AnimatedBuilder(
          animation: AppThemeController.instance,
          builder: (context, _) => MaterialApp(
            title: "Smartcart",
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: AppThemeController.instance.themeMode,
            routes: {"/register": (_) => const RegisterPage()},
            home: const AuthGate(),
          ),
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
            return RepositoryProvider<ProductsRepository>(
              create: (_) => ProductsRepositoryImpl(),
              child: BlocProvider(
                create: (context) =>
                    ProductsBloc(repository: context.read<ProductsRepository>())
                      ..add(LoadProducts()),
                child: const MainNavigation(),
              ),
            );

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final photoUrl = authState.user?.photoUrl;

        Widget profileImage({double size = 35}) {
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
                      errorBuilder: (_, _, _) =>
                          Icon(Icons.person, size: size * 0.8),
                    )
                  : Icon(Icons.person_outline, size: size * 0.8),
            ),
          );
        }

        final pages = <Widget>[
          const DashboardPage(),
          const ShoppingListsPage(),

          BlocBuilder<ProductsBloc, ProductsState>(
            builder: (context, state) {
              return ProductsPage(
                products: state.filteredProducts,
                isLoading: state.status == ProductsStatus.loading,
                errorMessage: state.errorMessage,
                onToggleFavorite: (product) async {
                  context.read<ProductsBloc>().add(
                    ToggleProductFavorite(product.id),
                  );
                },
                onDelete: (id) async {
                  context.read<ProductsBloc>().add(DeleteProduct(id));
                },
                onSave: (product) async {
                  if (product.id.isEmpty) {
                    context.read<ProductsBloc>().add(AddProduct(product));
                  } else {
                    context.read<ProductsBloc>().add(UpdateProduct(product));
                  }
                },
              );
            },
          ),

          const HistoryPage(),
          const ProfilePage(),
        ];

        final destinations = <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 28),
            selectedIcon: Icon(Icons.home, size: 28),
            label: "Início",
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined, size: 28),
            selectedIcon: Icon(Icons.shopping_cart, size: 28),
            label: "Listas",
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined, size: 28),
            selectedIcon: Icon(Icons.inventory_2, size: 28),
            label: "Produtos",
          ),
          const NavigationDestination(
            icon: Icon(Icons.history, size: 28),
            selectedIcon: Icon(Icons.history, size: 28),
            label: "Histórico",
          ),
          NavigationDestination(
            icon: profileImage(),
            selectedIcon: profileImage(),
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
                      destinations: destinations.map((destination) {
                        return NavigationRailDestination(
                          icon: destination.icon,
                          selectedIcon:
                              destination.selectedIcon ?? destination.icon,
                          label: Text(destination.label),
                        );
                      }).toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: IndexedStack(
                        index: selectedIndex,
                        children: pages,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: IndexedStack(index: selectedIndex, children: pages),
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
