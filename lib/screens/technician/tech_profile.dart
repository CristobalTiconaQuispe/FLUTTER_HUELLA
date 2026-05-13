import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/role_badge.dart';

// Pantalla de perfil del técnico.
// Muestra información personal del usuario autenticado.
//
// En producción, aquí podría haber:
// - Edición de perfil (nombre, email, teléfono)
// - Cambio de contraseña
// - Preferencias de notificación
// - Foto de perfil (usando image_picker)
class TechProfileScreen extends StatelessWidget {
  const TechProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);
    if (user == null) {
      return const Center(child: Text('No hay información de usuario'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar grande
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.roleTech.withAlpha(30),
            child:             Text(
              user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.roleTech),
            ),
          ),
          const SizedBox(height: 16),
          // Nombre y rol
          Text(
            user.fullName,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          RoleBadge(role: user.role),
          const SizedBox(height: 24),

          // Información detallada
          _buildInfoCard(context, 'Información Personal', [
            _buildInfoRow(Icons.person_outline, 'Username', user.username),
            _buildInfoRow(Icons.email_outlined, 'Email', user.email),
            _buildInfoRow(Icons.phone_outlined, 'Teléfono', user.phone ?? 'No registrado'),
            _buildInfoRow(Icons.calendar_today, 'Miembro desde', _formatDate(user.createdAt)),
          ]),

          const SizedBox(height: 12),

          // Estado de la cuenta
          Card(
            child: ListTile(
              leading: Icon(
                user.isActive ? Icons.check_circle : Icons.block,
                color: user.isActive ? AppColors.success : AppColors.error,
              ),
              title: Text(user.isActive ? 'Cuenta Activa' : 'Cuenta Inactiva'),
              subtitle: Text(
                user.isActive ? 'Tu cuenta está en buen estado' : 'Contacta al administrador',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.roleTech),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
