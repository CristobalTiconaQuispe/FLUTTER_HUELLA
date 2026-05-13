import '../models/user_model.dart';
import 'mock_data_service.dart';

// Capa de Servicio de Autenticación.
// Separa la lógica de autenticación de la interfaz de usuario.
// Esto permite cambiar la implementación (mock -> real API) sin tocar el UI.
class AuthService {
  // Simula una llamada a un endpoint de login.
  // Retorna el usuario si las credenciales son correctas, null si no.
  // En un entorno real, aquí haríamos una petición HTTP a un backend.
  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {
    // Simulamos latencia de red
    await Future.delayed(const Duration(seconds: 1));

    final user = MockDataService.authenticate(username, password);
    return user;
  }

  // Simula verificar si existe una sesión activa (token guardado localmente).
  // En producción, aquí verificaríamos un JWT almacenado en SharedPreferences
  // o flutter_secure_storage.
  Future<UserModel?> checkSession() async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Simulamos que no hay sesión activa para mostrar el flujo de login
    return null;
  }

  // Simula cerrar sesión (limpiar token, shared preferences, etc.)
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // En producción: limpiar token de SharedPreferences
  }
}
