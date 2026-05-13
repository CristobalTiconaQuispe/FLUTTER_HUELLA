import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/user_tile.dart';
import '../../screens/admin/manage_technicians.dart';
import '../../screens/admin/manage_users.dart';
import '../../screens/admin/admin_stats.dart';
import '../../services/mock_data_service.dart';

// Dashboard del Administrador.
// Es la pantalla principal después del login para rol admin.
//
// Funcionalidades:
// - Cards de estadísticas visuales
// - Acceso rápido a gestión de técnicos y usuarios
// - Bottom navigation para navegar entre secciones
// - Botón de cerrar sesión y cambio de tema
//
// Arquitectura:
// - Usa AuthProvider para obtener datos de usuarios
// - Usa MockDataService para estadísticas (en producción sería un DashboardService)
// - Los widgets hijos (StatCard, UserTile) son reutilizables
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  // Las pantallas del bottom navigation
  late final List<Widget> _screens = [
    const _AdminHome(),
    const ManageTechniciansScreen(),
    const ManageUsersScreen(),
    const AdminStatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        actions: [
          // Botón para cambiar tema
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              // Toggle theme via provider
              context.read<ThemeProvider>().toggleTheme();
            },
            tooltip: 'Cambiar tema',
          ),
          // Botón de cerrar sesión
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
              if (confirmed == true) {
                await auth.logout();
              }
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
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Técnicos'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Usuarios'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Estadísticas'),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0: return 'Panel Admin';
      case 1: return 'Gestión de Técnicos';
      case 2: return 'Gestión de Usuarios';
      case 3: return 'Estadísticas';
      default: return 'Admin';
    }
  }
}

// Pantalla de inicio del admin con estadísticas resumidas
class _AdminHome extends StatelessWidget {
  const _AdminHome();

  @override
  Widget build(BuildContext context) {
    final stats = MockDataService.getAdminStats();
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Saludo al administrador
          Text(
            'Bienvenido, ${auth.user?.fullName ?? 'Admin'}',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Resumen del sistema',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(153),
            ),
          ),
          const SizedBox(height: 20),

          // Grid de estadísticas
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Usuarios',
                  value: '${stats['totalUsers']}',
                  icon: Icons.people,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Activos',
                  value: '${stats['activeUsers']}',
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Técnicos',
                  value: '${stats['totalTechs']}',
                  icon: Icons.build,
                  color: AppColors.roleTech,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Tareas Pend.',
                  value: '${stats['pendingTasks']}',
                  icon: Icons.pending_actions,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Últimos usuarios registrados
          Text(
            'Usuarios Recientes',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...auth.users.take(3).map((user) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: UserTile(user: user),
          )),
        ],
      ),
    );
  }
}

