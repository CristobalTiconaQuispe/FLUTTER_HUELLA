import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/mock_data_service.dart';

// TaskProvider: Gestiona las tareas en la aplicación.
// Sigue el mismo patrón que AuthProvider con ChangeNotifier.
class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  bool _loading = false;

  List<TaskModel> get tasks => _tasks;
  bool get loading => _loading;

  // Cargar tareas para un técnico específico
  void loadTasksForTechnician(String userId) {
    _loading = true;
    notifyListeners();

    // Simulamos delay de carga
    Future.delayed(const Duration(milliseconds: 300), () {
      _tasks = MockDataService.getTasksForTechnician(userId);
      _loading = false;
      notifyListeners();
    });
  }

  // Cargar todas las tareas
  void loadAllTasks() {
    _loading = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 300), () {
      _tasks = List.from(MockDataService.tasks);
      _loading = false;
      notifyListeners();
    });
  }

  // Actualizar estado de una tarea
  void updateTaskStatus(String taskId, TaskStatus newStatus) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(
        status: newStatus,
        completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
      );

      // También actualizamos en MockDataService para persistencia entre pantallas
      final mockIndex = MockDataService.tasks.indexWhere((t) => t.id == taskId);
      if (mockIndex != -1) {
        MockDataService.tasks[mockIndex] = _tasks[index];
      }

      notifyListeners();
    }
  }

  // Obtener tareas por estado
  List<TaskModel> getTasksByStatus(TaskStatus status) {
    return _tasks.where((t) => t.status == status).toList();
  }

  // Contar tareas por estado
  int get pendingCount => _tasks.where((t) => t.status == TaskStatus.pending).length;
  int get inProgressCount => _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get completedCount => _tasks.where((t) => t.status == TaskStatus.completed).length;
}
