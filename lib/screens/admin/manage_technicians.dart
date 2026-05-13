import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/user_tile.dart';

// Pantalla de gestión de técnicos (solo admin).
// Permite ver, activar/desactivar y editar técnicos.
//
// En un entorno real, aquí se conectaría con un servicio de usuarios
// que haría llamadas CRUD a la API REST.
class ManageTechniciansScreen extends StatelessWidget {
  const ManageTechniciansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final techs = auth.technicians;

    if (techs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay técnicos registrados', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: techs.length,
      itemBuilder: (context, index) {
        final tech = techs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: UserTile(
            user: tech,
            onEdit: () => _showEditDialog(context, tech),
            onToggleActive: () => auth.toggleUserActiveStatus(tech.id),
          ),
        );
      },
    );
  }

  // Diálogo para editar un técnico
  void _showEditDialog(BuildContext context, UserModel tech) {
    final nameController = TextEditingController(text: tech.fullName);
    final emailController = TextEditingController(text: tech.email);
    final phoneController = TextEditingController(text: tech.phone ?? '');
    final auth = context.read<AuthProvider>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar Técnico'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre completo', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final updated = tech.copyWith(
                fullName: nameController.text.trim(),
                email: emailController.text.trim(),
                phone: phoneController.text.trim(),
              );
              auth.updateUser(updated);
              Navigator.pop(dialogContext);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
