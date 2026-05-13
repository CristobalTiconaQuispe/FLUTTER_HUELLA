import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/auth_role.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import '../services/mock_data_service.dart';

// AuthProvider: Gestiona todo el estado de autenticación de la aplicación.
// Usamos ChangeNotifier + Provider en lugar de Bloc porque:
// 1. Menos boilerplate para una app de este tamaño
// 2. Suficiente para manejar estados de carga, error y datos
// 3. Más fácil de entender para aprendizaje
//
// Los estados posibles son:
// - loading: Mostrando indicador de carga
// - authenticated: Usuario logueado con su rol
// - unauthenticated: No hay sesión activa
// - error: Ocurrió un error en la autenticación
enum AuthStatus { loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final BiometricService _biometricService = BiometricService();

  AuthStatus _status = AuthStatus.loading;
  UserModel? _user;
  String? _errorMessage;
  bool _rememberMe = false;
  bool _biometricAvailable = false;
  bool _biometricLoading = false;

  // Getters para que el UI pueda leer el estado
  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get biometricAvailable => _biometricAvailable;
  bool get biometricLoading => _biometricLoading;

  // Getter helper para saber el rol del usuario actual
  AuthRole? get userRole => _user?.role;

  // Verifica si hay sesión activa al iniciar la app
  Future<void> checkSession() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final user = await _authService.checkSession();
      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Error al verificar sesión';
    }
    notifyListeners();

    // Verificar disponibilidad biométrica
    _biometricAvailable = await _biometricService.isBiometricAvailable();
    notifyListeners();
  }

  // Login con username y contraseña
  Future<bool> login(String username, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.login(username: username, password: password);
      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _status = AuthStatus.unauthenticated;
        _errorMessage = 'Credenciales inválidas. Intenta de nuevo.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Error de conexión. Verifica tu red.';
      notifyListeners();
      return false;
    }
  }

  // Login biométrico simulado
  Future<bool> loginWithBiometrics() async {
    _biometricLoading = true;
    notifyListeners();

    try {
      final user = await _biometricService.biometricLogin();
      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
        _biometricLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Autenticación biométrica fallida';
        _biometricLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error en autenticación biométrica';
      _biometricLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // Alternar "Recordar sesión"
  void toggleRememberMe() {
    _rememberMe = !_rememberMe;
    notifyListeners();
  }

  // CRUD de usuarios (solo administradores)
  void createUser(UserModel newUser) {
    // En producción: llamar a una API POST /users
    // Aquí solo simulamos agregándolo a la lista mock
    // Nota: en una app real, el provider se comunicaría con el servicio
    MockDataService.users.add(newUser);
    notifyListeners();
  }

  void toggleUserActiveStatus(String userId) {
    final index = MockDataService.users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final user = MockDataService.users[index];
      MockDataService.users[index] = user.copyWith(isActive: !user.isActive);
      notifyListeners();
    }
  }

  void updateUser(UserModel updatedUser) {
    final index = MockDataService.users.indexWhere((u) => u.id == updatedUser.id);
    if (index != -1) {
      MockDataService.users[index] = updatedUser;
      notifyListeners();
    }
  }

  // Obtener listas filtradas
  List<UserModel> get users => List.unmodifiable(MockDataService.users);
  List<UserModel> get allUsers => List.unmodifiable(MockDataService.users);
  List<UserModel> get admins => MockDataService.getUsersByRole(AuthRole.admin);
  List<UserModel> get technicians => MockDataService.getUsersByRole(AuthRole.technician);
  List<UserModel> get regularUsers => MockDataService.getUsersByRole(AuthRole.user);
}
