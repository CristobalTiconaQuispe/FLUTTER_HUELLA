import '../models/user_model.dart';
import 'mock_data_service.dart';

// Servicio de Autenticación Biométrica.
// En una app real, usaríamos paquetes como:
// - local_auth (Flutter): https://pub.dev/packages/local_auth
// - Este paquete abstrae la biometría nativa de Android (BiometricPrompt)
//   y iOS (LocalAuthentication framework).
//
// Flujo real en Android:
//   1. Crear un BiometricPrompt con un callback de autenticación
//   2. El sistema muestra el diálogo nativo de huella/rostro
//   3. Al autenticarse, el callback recibe el resultado
//   4. Se genera un token de sesión biométrica
//
// Flujo real en iOS:
//   1. LAContext evalúa políticas de biometría (TouchID/FaceID)
//   2. El sistema muestra el diálogo nativo
//   3. El callback devuelve éxito/error
//
// Este servicio SIMULA ese comportamiento para desarrollo frontend.
class BiometricService {
  // Simula la verificación biométrica.
  // Retorna true si la huella/rostro coincide.
  // En producción, usarías local_auth.authenticate()
  Future<bool> authenticate() async {
    // Simulamos el tiempo que toma la autenticación biométrica real
    await Future.delayed(const Duration(seconds: 2));
    // Simulamos éxito en la autenticación
    return true;
  }

  // Simula verificar si el dispositivo soporta biometría.
  // En producción: local_auth.canCheckBiometrics
  Future<bool> isBiometricAvailable() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Simulamos que siempre está disponible para propósitos de prueba
    return true;
  }

  // Simula obtener el tipo de biometría disponible.
  // En producción: local_auth.getAvailableBiometrics()
  // Retorna: [BiometricType.fingerprint] o [BiometricType.face] o [BiometricType.iris]
  Future<String> getBiometricType() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return 'fingerprint'; // fingerprint, face, iris
  }

  // Autenticación biométrica que retorna el usuario mockeado
  Future<UserModel?> biometricLogin() async {
    final authenticated = await authenticate();
    if (!authenticated) return null;

    // Simulamos que la biometría identifica al usuario "admin"
    // En producción: el token biométrico se asocia a un usuario
    return MockDataService.users.firstWhere(
      (u) => u.username == 'admin',
    );
  }
}
