import 'package:flutter/material.dart';
import '../config/theme/app_colors.dart';
import '../models/auth_role.dart';
import '../models/user_model.dart';
import 'role_badge.dart';

// Widget de tarjeta para mostrar un usuario en listas.
// Muestra: foto, nombre, email, rol, estado activo/inactivo.
// Acepta callbacks para acciones (editar, toggle activo).
class UserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;

  const UserTile({
    super.key,
    required this.user,
    this.onEdit,
    this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar con inicial del usuario
            CircleAvatar(
              radius: 24,
              backgroundColor: _getAvatarColor().withAlpha(30),
              child: Text(
                user.fullName.isNotEmpty
                    ? user.fullName[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getAvatarColor(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Información del usuario
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(153),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RoleBadge(role: user.role, compact: true),
                      const SizedBox(width: 8),
                      // Indicador de estado activo/inactivo
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? AppColors.success.withAlpha(20)
                              : AppColors.error.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          user.isActive ? 'Activo' : 'Inactivo',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: user.isActive ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Acciones
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onToggleActive != null)
                  IconButton(
                    icon: Icon(
                      user.isActive ? Icons.block : Icons.check_circle_outline,
                      color: user.isActive ? AppColors.error : AppColors.success,
                    ),
                    onPressed: onToggleActive,
                    tooltip: user.isActive ? 'Desactivar' : 'Activar',
                  ),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                    tooltip: 'Editar',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getAvatarColor() {
    return switch (user.role) {
      AuthRole.admin => AppColors.roleAdmin,
      AuthRole.technician => AppColors.roleTech,
      AuthRole.user => AppColors.roleUser,
    };
  }
}
