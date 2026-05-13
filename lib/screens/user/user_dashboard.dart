import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/role_badge.dart';
import 'user_requests.dart';

// Dashboard del Usuario regular.
// Pantalla principal después del login para rol user.
//
// Es una pantalla simple y limpia que muestra:
// - Información personal del usuario
// - Estado de sus solicitudes
// - Navegación simple
//
// El usuario NO tiene acceso a gestión de otros usuarios ni tareas.
// Solo puede ver su propia información y el estado de sus solicitudes.
class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    const _UserHome(),
    const UserRequestsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
            tooltip: 'Cambiar tema',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás seguro de cerrar sesión?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cerrar sesión')),
                  ],
                ),
              );
              if (confirmed == true) await auth.logout();
            },
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Mi Perfil'),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: 'Solicitudes'),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0: return 'Mi Perfil';
      case 1: return 'Mis Solicitudes';
      default: return 'Usuario';
    }
  }
}

// Pantalla de inicio del usuario
class _UserHome extends StatelessWidget {
  const _UserHome();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const Center(child: Text('No hay información'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Header con avatar
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.roleUser.withAlpha(30),
                  child: Text(
                    user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                    style:                     TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.roleUser,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.fullName,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                RoleBadge(role: user.role),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Información personal
          Text(
            'Información Personal',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _buildDetailTile(context, Icons.person_outline, 'Username', user.username),
                const Divider(height: 1),
                _buildDetailTile(context, Icons.email_outlined, 'Email', user.email),
                const Divider(height: 1),
                _buildDetailTile(context, Icons.phone_outlined, 'Teléfono', user.phone ?? 'No registrado'),
                const Divider(height: 1),
                _buildDetailTile(context, Icons.calendar_today, 'Miembro desde', _formatDate(user.createdAt)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Estado de la cuenta
          Card(
            child: ListTile(
              leading: Icon(
                user.isActive ? Icons.check_circle : Icons.block,
                color: user.isActive ? AppColors.success : AppColors.error,
                size: 28,
              ),
              title: Text(
                user.isActive ? 'Cuenta Activa' : 'Cuenta Inactiva',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                user.isActive
                    ? 'Tu cuenta está en buen estado'
                    : 'Esta cuenta ha sido desactivada por el administrador',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: user.isActive ? AppColors.success.withAlpha(20) : AppColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.isActive ? 'Activo' : 'Inactivo',
                  style: TextStyle(
                    color: user.isActive ? AppColors.success : AppColors.error,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTile(BuildContext context, IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.roleUser),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15)),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
