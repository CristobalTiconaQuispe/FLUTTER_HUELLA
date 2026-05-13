import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/task_card.dart';
import 'tech_profile.dart';
import 'tech_history.dart';

// Dashboard del Técnico.
// Pantalla principal después del login para rol technician.
//
// Muestra:
// - Saludo personalizado
// - Resumen de tareas (pendientes, en progreso, completadas)
// - Lista de tareas asignadas
// - Navegación a perfil e historial
//
// El técnico puede cambiar el estado de sus tareas directamente
// desde la tarjeta (pendiente -> en progreso -> completada).
class TechDashboard extends StatefulWidget {
  const TechDashboard({super.key});

  @override
  State<TechDashboard> createState() => _TechDashboardState();
}

class _TechDashboardState extends State<TechDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    const _TechHome(),
    const TechProfileScreen(),
    const TechHistoryScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Cargar tareas del técnico actual al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final taskProvider = context.read<TaskProvider>();
      if (auth.user != null) {
        taskProvider.loadTasksForTechnician(auth.user!.id);
      }
    });
  }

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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Historial'),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0: return 'Panel Técnico';
      case 1: return 'Mi Perfil';
      case 2: return 'Historial';
      default: return 'Técnico';
    }
  }
}

// Pantalla de inicio del técnico
class _TechHome extends StatelessWidget {
  const _TechHome();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Saludo
          Text(
            'Hola, ${auth.user?.fullName.split(' ').first ?? 'Técnico'}',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Gestiona tus tareas asignadas',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(153),
            ),
          ),
          const SizedBox(height: 20),

          // Resumen de tareas
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Pendientes',
                  value: '${taskProvider.pendingCount}',
                  icon: Icons.schedule,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'En Progreso',
                  value: '${taskProvider.inProgressCount}',
                  icon: Icons.sync,
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Completadas',
                  value: '${taskProvider.completedCount}',
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Total',
                  value: '${taskProvider.tasks.length}',
                  icon: Icons.assignment,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Tareas actuales
          Text(
            'Tareas Asignadas',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          if (taskProvider.loading)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (taskProvider.tasks.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.task_alt, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text('No tienes tareas asignadas', style: TextStyle(color: Colors.grey[500])),
                  ],
                ),
              ),
            )
          else
            ...taskProvider.tasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaskCard(
                task: task,
                onStatusChange: () => _showStatusChangeDialog(context, task, taskProvider),
              ),
            )),
        ],
      ),
    );
  }

  // Diálogo para cambiar el estado de una tarea
  void _showStatusChangeDialog(BuildContext context, TaskModel task, TaskProvider taskProvider) {
    final statuses = TaskStatus.values;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cambiar estado de tarea', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...statuses.map((status) => ListTile(
              leading: Icon(_statusIcon(status), color: _statusColor(status)),
              title: Text(status.displayName),
              subtitle: Text(status.description, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              selected: task.status == status,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                taskProvider.updateTaskStatus(task.id, status);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending: return Icons.schedule;
      case TaskStatus.inProgress: return Icons.sync;
      case TaskStatus.completed: return Icons.check_circle;
      case TaskStatus.cancelled: return Icons.cancel;
    }
  }

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending: return AppColors.warning;
      case TaskStatus.inProgress: return AppColors.info;
      case TaskStatus.completed: return AppColors.success;
      case TaskStatus.cancelled: return AppColors.error;
    }
  }
}
