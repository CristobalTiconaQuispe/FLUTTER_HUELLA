import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../widgets/task_card.dart';

// Pantalla de historial del técnico.
// Muestra las tareas completadas y canceladas.
//
// Separa visualmente las tareas activas de las finalizadas
// para que el técnico pueda ver su historial de trabajo.
class TechHistoryScreen extends StatefulWidget {
  const TechHistoryScreen({super.key});

  @override
  State<TechHistoryScreen> createState() => _TechHistoryScreenState();
}

class _TechHistoryScreenState extends State<TechHistoryScreen> {
  // Controlador para pestañas: Completadas | Canceladas
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    final completedTasks = taskProvider.getTasksByStatus(TaskStatus.completed);
    final cancelledTasks = taskProvider.getTasksByStatus(TaskStatus.cancelled);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tabs de filtro
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildTab(context, 'Completadas', completedTasks.length, 0, AppColors.success),
              const SizedBox(width: 12),
              _buildTab(context, 'Canceladas', cancelledTasks.length, 1, AppColors.error),
            ],
          ),
        ),

        // Lista de tareas filtradas
        Expanded(
          child: _selectedTab == 0
              ? _buildTaskList(context, completedTasks, 'No hay tareas completadas aún', Icons.task_alt)
              : _buildTaskList(context, cancelledTasks, 'No hay tareas canceladas', Icons.cancel),
        ),
      ],
    );
  }

  Widget _buildTab(BuildContext context, String label, int count, int index, Color color) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withAlpha(20) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey.withAlpha(60),
            ),
          ),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : Colors.grey,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? color : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, List<TaskModel> tasks, String emptyMessage, IconData emptyIcon) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(emptyMessage, style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: tasks.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TaskCard(task: tasks[index]),
      ),
    );
  }
}
