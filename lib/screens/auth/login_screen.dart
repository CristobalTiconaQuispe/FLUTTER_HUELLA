import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/biometric_dialog.dart';

// Pantalla de Login.
// Diseñada con un enfoque moderno y profesional.
//
// Elementos clave:
// - Inputs con validación visual (borde rojo si hay error)
// - Botón de carga mientras autentica
// - Recordar sesión (simulado)
// - Inicio con huella digital (biométrico simulado)
// - Manejo visual de errores con animación
//
// Separación de responsabilidades:
// - UI: LoginScreen (widgets, animaciones, layout)
// - Lógica de autenticación: AuthProvider (estado, reglas de negocio)
// - Lógica de red: AuthService (HTTP requests simulados)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    if (!success && mounted) {
      _shakeController.forward(from: 0);
    }
  }

  Future<void> _handleBiometric() async {
    // Mostramos diálogo biométrico educativo
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const BiometricDialog(),
    );

    if (result == true && mounted) {
      final auth = context.read<AuthProvider>();
      await auth.loginWithBiometrics();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              children: [
                // Header con diseño de curva
                Container(
                  height: size.height * 0.3,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [AppColors.surfaceDark, AppColors.cardDark]
                          : [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(30),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.hexagon_outlined,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Bienvenido',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inicia sesión para continuar',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withAlpha(179),
                        ),
                      ),
                    ],
                  ),
                ),

                // Formulario de login
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                      key: _formKey,
                      child: AnimatedBuilder(
                        animation: _shakeAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(
                              // Efecto de shake horizontal
                              _shakeAnimation.value * (DateTime.now().millisecondsSinceEpoch % 2 == 0 ? 1 : -1),
                              0,
                            ),
                            child: child,
                          );
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 32),
                            // Input de usuario
                            CustomTextField(
                              controller: _usernameController,
                              label: 'Usuario',
                              hint: 'Ingresa tu usuario',
                              prefixIcon: Icons.person_outline,
                              keyboardType: TextInputType.text,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'El usuario es requerido';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            // Input de contraseña
                            CustomTextField(
                              controller: _passwordController,
                              label: 'Contraseña',
                              hint: 'Ingresa tu contraseña',
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'La contraseña es requerida';
                                }
                                if (value.length < 4) {
                                  return 'Mínimo 4 caracteres';
                                }
                                return null;
                              },
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Recordar sesión
                            Consumer<AuthProvider>(
                              builder: (context, auth, _) {
                                return Row(
                                  children: [
                                    SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: Checkbox(
                                        value: auth.rememberMe,
                                        onChanged: (_) => auth.toggleRememberMe(),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Recordar sesión',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 20),

                            // Botón de login
                            Consumer<AuthProvider>(
                              builder: (context, auth, _) {
                                return LoadingButton(
                                  label: 'Iniciar Sesión',
                                  isLoading: auth.status == AuthStatus.loading && !auth.biometricLoading,
                                  icon: Icons.login,
                                  onPressed: _handleLogin,
                                );
                              },
                            ),
                            const SizedBox(height: 16),

                            // Separador
                            Row(
                              children: [
                                Expanded(child: Divider(color: isDark ? Colors.grey[700] : Colors.grey[300])),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'O',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.grey[500] : Colors.grey[400],
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: isDark ? Colors.grey[700] : Colors.grey[300])),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Botón biométrico
                            Consumer<AuthProvider>(
                              builder: (context, auth, _) {
                                return SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: auth.biometricAvailable ? _handleBiometric : null,
                                    icon: Icon(
                                      Icons.fingerprint,
                                      color: auth.biometricAvailable ? AppColors.primary : Colors.grey,
                                    ),
                                    label: Text(
                                      'Iniciar con huella digital',
                                      style: TextStyle(
                                        color: auth.biometricAvailable ? null : Colors.grey,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),

                            // Mensaje de error animado (si existe)
                            Consumer<AuthProvider>(
                              builder: (context, auth, _) {
                                if (auth.errorMessage == null) {
                                  return const SizedBox.shrink();
                                }
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withAlpha(20),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.error.withAlpha(60)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          auth.errorMessage!,
                                          style: const TextStyle(
                                            color: AppColors.error,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
