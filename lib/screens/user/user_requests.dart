import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';

// Pantalla de solicitudes del usuario regular.
// Muestra el estado de las solicitudes que el usuario ha realizado.
//
// En una app real, el usuario podría:
// - Crear nuevas solicitudes (tickets de soporte)
// - Ver el progreso de sus solicitudes existentes
// - Comunicarse con el técnico asignado
//
// Como es un usuario regular (no técnico), solo ve información,
// no puede modificar ni gestionar nada.
class UserRequestsScreen extends StatelessWidget {
  const UserRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Simulamos solicitudes de ejemplo para el usuario
    // En producción, estas vendrían del backend filtradas por el ID del usuario
    final sampleRequests = [
      _RequestItem(
        id: 'REQ-001',
        title: 'Soporte técnico - Laptop',
        description: 'Problema con el cargador de la laptop',
        date: '12/05/2026',
        status: _RequestStatus.inProgress,
      ),
      _RequestItem(
        id: 'REQ-002',
        title: 'Acceso a sistema',
        description: 'Solicitud de permisos para el nuevo módulo',
        date: '10/05/2026',
        status: _RequestStatus.completed,
      ),
      _RequestItem(
        id: 'REQ-003',
        title: 'Instalación de software',
        description: 'Solicitud de instalación de Adobe Creative Cloud',
        date: '08/05/2026',
        status: _RequestStatus.pending,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Mis Solicitudes',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Estado de tus solicitudes de soporte',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(153),
          ),
        ),
        const SizedBox(height: 20),

        // Resumen visual de solicitudes
        Row(
          children: [
            _buildMiniStat(context, 'Pendientes', sampleRequests.where((r) => r.status == _RequestStatus.pending).length.toString(), AppColors.warning),
            const SizedBox(width: 12),
            _buildMiniStat(context, 'En Progreso', sampleRequests.where((r) => r.status == _RequestStatus.inProgress).length.toString(), AppColors.info),
            const SizedBox(width: 12),
            _buildMiniStat(context, 'Completadas', sampleRequests.where((r) => r.status == _RequestStatus.completed).length.toString(), AppColors.success),
          ],
        ),
        const SizedBox(height: 24),

        // Lista de solicitudes
        ...sampleRequests.map((request) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildRequestCard(context, request, theme),
        )),
      ],
    );
  }

  Widget _buildMiniStat(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, _RequestItem request, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(request.status).withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.id,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _statusColor(request.status),
                    ),
                  ),
                ),
                const Spacer(),
                _buildStatusBadge(request.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              request.title,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(153),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  request.date,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(_RequestStatus status) {
    Color color;
    String label;

    switch (status) {
      case _RequestStatus.pending:
        color = AppColors.warning;
        label = 'Pendiente';
      case _RequestStatus.inProgress:
        color = AppColors.info;
        label = 'En Progreso';
      case _RequestStatus.completed:
        color = AppColors.success;
        label = 'Completada';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Color _statusColor(_RequestStatus status) {
    switch (status) {
      case _RequestStatus.pending: return AppColors.warning;
      case _RequestStatus.inProgress: return AppColors.info;
      case _RequestStatus.completed: return AppColors.success;
    }
  }
}

// Modelo interno para solicitudes de usuario
enum _RequestStatus { pending, inProgress, completed }

class _RequestItem {
  final String id;
  final String title;
  final String description;
  final String date;
  final _RequestStatus status;

  const _RequestItem({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
  });
}
