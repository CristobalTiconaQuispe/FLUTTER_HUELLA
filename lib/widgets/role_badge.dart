import 'package:flutter/material.dart';
import '../config/theme/app_colors.dart';
import '../models/auth_role.dart';

// Widget que muestra el rol del usuario como una etiqueta visual.
// Cada rol tiene un color distinto para identificación rápida.
class RoleBadge extends StatelessWidget {
  final AuthRole role;
  final bool compact;

  const RoleBadge({
    super.key,
    required this.role,
    this.compact = false,
  });

  Color get _roleColor {
    switch (role) {
      case AuthRole.admin:
        return AppColors.roleAdmin;
      case AuthRole.technician:
        return AppColors.roleTech;
      case AuthRole.user:
        return AppColors.roleUser;
    }
  }

  IconData get _roleIcon {
    switch (role) {
      case AuthRole.admin:
        return Icons.shield;
      case AuthRole.technician:
        return Icons.build;
      case AuthRole.user:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: _roleColor.withAlpha(isDark ? 40 : 20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _roleColor.withAlpha(80), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_roleIcon, size: compact ? 12 : 16, color: _roleColor),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(
              role.displayName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _roleColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
