import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme/app_theme.dart';
import 'models/auth_role.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/technician/tech_dashboard.dart';
import 'screens/user/user_dashboard.dart';

// Widget principal de la aplicación.
// Configura el tema, los providers y el enrutamiento basado en autenticación.
//
// Provider: Inyectamos los providers en la raíz para que toda la app
// pueda acceder al estado de autenticación y tema.
//
// Flujo de navegación:
//   AuthProvider.status:
//     - loading: SplashScreen
//     - unauthenticated: LoginScreen
//     - authenticated -> user.role:
//       - admin: AdminDashboard
//       - technician: TechDashboard
//       - user: UserDashboard
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Enterprise App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const AuthGate(),
    );
  }
}

// AuthGate: Escucha el estado de autenticación y redirige.
// Este patrón se llama "Gate" o "Router" y es común en Flutter
// para manejar navegación basada en estado de autenticación.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.loading:
        return const SplashScreen();

      case AuthStatus.unauthenticated:
      case AuthStatus.error:
        return const LoginScreen();

      case AuthStatus.authenticated:
        final role = auth.userRole;
        if (role == null) return const LoginScreen();

        switch (role) {
          case AuthRole.admin:
            return const AdminDashboard();
          case AuthRole.technician:
            return const TechDashboard();
          case AuthRole.user:
            return const UserDashboard();
        }
    }
  }
}
