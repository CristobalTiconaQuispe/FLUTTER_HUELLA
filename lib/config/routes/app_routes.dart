import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';

// Centralizamos todas las rutas de la aplicación.
// Esto facilita el mantenimiento y la navegación programática.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String adminDashboard = '/admin';
  static const String adminTechs = '/admin/technicians';
  static const String adminUsers = '/admin/users';
  static const String adminStats = '/admin/stats';
  static const String techDashboard = '/tech';
  static const String techTasks = '/tech/tasks';
  static const String techProfile = '/tech/profile';
  static const String techHistory = '/tech/history';
  static const String userDashboard = '/user';
  static const String userRequests = '/user/requests';

  static Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
  };

  // Generador de rutas para manejar navegación con argumentos
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const SplashScreen(),
    );
  }
}
