import 'user_model.dart';

// Representa el estado de una tarea o actividad
enum TaskStatus {
  pending('Pendiente', 'Esperando asignación'),
  inProgress('En Progreso', 'Trabajando en ello'),
  completed('Completada', 'Finalizada correctamente'),
  cancelled('Cancelada', 'Cancelada');

  final String displayName;
  final String description;
  const TaskStatus(this.displayName, this.description);
}

// Modelo de Tarea. Representa una actividad que un técnico debe realizar.
class TaskModel {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final UserModel assignedBy; // Quién creó la tarea
  final UserModel? assignedTo; // Técnico asignado
  final DateTime createdAt;
  final DateTime? completedAt;
  final String priority; // 'alta', 'media', 'baja'

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.status = TaskStatus.pending,
    required this.assignedBy,
    this.assignedTo,
    DateTime? createdAt,
    this.completedAt,
    this.priority = 'media',
  }) : createdAt = createdAt ?? DateTime.now();

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    UserModel? assignedBy,
    UserModel? assignedTo,
    DateTime? createdAt,
    DateTime? completedAt,
    String? priority,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      assignedBy: assignedBy ?? this.assignedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.name,
      'assignedById': assignedBy.id,
      'assignedToId': assignedTo?.id,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'priority': priority,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json, UserModel assignedBy, UserModel? assignedTo) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: TaskStatus.values.firstWhere((s) => s.name == json['status']),
      assignedBy: assignedBy,
      assignedTo: assignedTo,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
      priority: json['priority'] as String? ?? 'media',
    );
  }
}
