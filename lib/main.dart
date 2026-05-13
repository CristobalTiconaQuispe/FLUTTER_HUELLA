import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';

// Punto de entrada de la aplicación.
// Aquí inicializamos los providers que toda la app va a necesitar.
//
// ¿Por qué Provider?
// - Es mantenido por el equipo de Flutter (parte de la fundación)
// - Escalable: podemos pasar a Riverpod si la app crece
// - Simple de entender: separated build + change notification
// - Suficiente para manejar estado global (auth, tema) sin sobreingeniería
//
// Si en el futuro la app crece mucho, podríamos migrar a Bloc o Riverpod.
// Pero para esta arquitectura limpia con roles, Provider es ideal.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authProvider = AuthProvider();

  runApp(
    MultiProvider(
      providers: [
        // Los providers se registran aquí, en orden de dependencia
        ChangeNotifierProvider(create: (_) => authProvider),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const App(),
    ),
  );

  // Verificar sesión después de mostrar la splash
  authProvider.checkSession();
}
