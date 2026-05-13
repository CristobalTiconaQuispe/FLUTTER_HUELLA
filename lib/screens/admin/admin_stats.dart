import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/stat_card.dart';

// Pantalla de estadísticas detalladas para el administrador.
// Muestra KPIs y datos agregados del sistema.
//
// En producción, estos datos vendrían de un endpoint de analytics
// con gráficos reales (charts_flutter, fl_chart, etc.).
class AdminStatsScreen extends StatelessWidget {
  const AdminStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = MockDataService.getAdminStats();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas del Sistema',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Sección de usuarios
          _buildSectionTitle(context, 'Usuarios', Icons.people),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatCard(title: 'Totales', value: '${stats['totalUsers']}', icon: Icons.people, color: AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(title: 'Activos', value: '${stats['activeUsers']}', icon: Icons.check_circle, color: AppColors.success)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatCard(title: 'Inactivos', value: '${stats['inactiveUsers']}', icon: Icons.block, color: AppColors.error)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(title: 'Administradores', value: '${stats['totalAdmins']}', icon: Icons.shield, color: AppColors.roleAdmin)),
            ],
          ),

          const SizedBox(height: 24),

          // Sección de tareas
          _buildSectionTitle(context, 'Tareas', Icons.task),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatCard(title: 'Pendientes', value: '${stats['pendingTasks']}', icon: Icons.schedule, color: AppColors.warning)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(title: 'En Progreso', value: '${stats['inProgressTasks']}', icon: Icons.sync, color: AppColors.info)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatCard(title: 'Completadas', value: '${stats['completedTasks']}', icon: Icons.check_circle, color: AppColors.success)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(title: 'Técnicos', value: '${stats['totalTechs']}', icon: Icons.build, color: AppColors.roleTech)),
            ],
          ),

          const SizedBox(height: 24),

          // Nota educativa sobre charts
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.info, size: 20),
                      const SizedBox(width: 8),
                      Text('¿Gráficas?', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'En producción, aquí irían gráficas reales usando paquetes como fl_chart o syncfusion_flutter_charts. '
                    'Los datos se obtendrían de un endpoint /api/stats o /api/dashboard del backend.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(153),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
