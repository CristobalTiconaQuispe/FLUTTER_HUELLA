import '../models/user_model.dart';
import '../models/task_model.dart';
import '../models/auth_role.dart';

// Servicio de datos simulados.
// Proporciona datos mock como si vinieran de una API real.
// Esto permite desarrollar y probar todo el frontend sin depender de un backend.
class MockDataService {
  // Usuarios mock con diferentes roles
  static final List<UserModel> users = [
    UserModel(
      id: '1',
      username: 'admin',
      fullName: 'Carlos Mendoza',
      email: 'carlos@empresa.com',
      role: AuthRole.admin,
      isActive: true,
      phone: '+52 55 1234 5678',
    ),
    UserModel(
      id: '2',
      username: 'tecnico1',
      fullName: 'Ana López',
      email: 'ana@empresa.com',
      role: AuthRole.technician,
      isActive: true,
      phone: '+52 55 2345 6789',
    ),
    UserModel(
      id: '3',
      username: 'tecnico2',
      fullName: 'Roberto Díaz',
      email: 'roberto@empresa.com',
      role: AuthRole.technician,
      isActive: true,
      phone: '+52 55 3456 7890',
    ),
    UserModel(
      id: '4',
      username: 'usuario1',
      fullName: 'María García',
      email: 'maria@correo.com',
      role: AuthRole.user,
      isActive: true,
    ),
    UserModel(
      id: '5',
      username: 'usuario2',
      fullName: 'Pedro Sánchez',
      email: 'pedro@correo.com',
      role: AuthRole.user,
      isActive: false,
    ),
    UserModel(
      id: '6',
      username: 'tecnico3',
      fullName: 'Laura Jiménez',
      email: 'laura@empresa.com',
      role: AuthRole.technician,
      isActive: true,
    ),
  ];

  // Tareas mock asignadas a técnicos
  static final List<TaskModel> tasks = [
    TaskModel(
      id: 'T1',
      title: 'Revisar servidor principal',
      description: 'Realizar mantenimiento preventivo al servidor principal en el data center.',
      status: TaskStatus.inProgress,
      assignedBy: users[0],
      assignedTo: users[1],
      priority: 'alta',
    ),
    TaskModel(
      id: 'T2',
      title: 'Instalar actualización de seguridad',
      description: 'Aplicar parches de seguridad a los equipos del departamento de ventas.',
      status: TaskStatus.pending,
      assignedBy: users[0],
      assignedTo: users[2],
      priority: 'alta',
    ),
    TaskModel(
      id: 'T3',
      title: 'Configurar VPN',
      description: 'Configurar acceso VPN para el nuevo empleado de desarrollo.',
      status: TaskStatus.completed,
      assignedBy: users[0],
      assignedTo: users[1],
      completedAt: DateTime.now().subtract(const Duration(days: 2)),
      priority: 'media',
    ),
    TaskModel(
      id: 'T4',
      title: 'Migrar base de datos',
      description: 'Migrar la base de datos de producción a la nueva versión.',
      status: TaskStatus.pending,
      assignedBy: users[0],
      assignedTo: users[5],
      priority: 'media',
    ),
    TaskModel(
      id: 'T5',
      title: 'Respaldo semanal',
      description: 'Realizar respaldo completo de los sistemas críticos.',
      status: TaskStatus.completed,
      assignedBy: users[0],
      assignedTo: users[2],
      completedAt: DateTime.now().subtract(const Duration(days: 1)),
      priority: 'baja',
    ),
  ];

  // Credenciales válidas para login (simulación)
  static const Map<String, String> validCredentials = {
    'admin': '123456',
    'tecnico1': '123456',
    'tecnico2': '123456',
    'tecnico3': '123456',
    'usuario1': '123456',
    'usuario2': '123456',
  };

  // Autentica un usuario por username y password
  static UserModel? authenticate(String username, String password) {
    if (validCredentials.containsKey(username) && validCredentials[username] == password) {
      try {
        return users.firstWhere((u) => u.username == username);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // Obtiene usuarios por rol
  static List<UserModel> getUsersByRole(AuthRole role) {
    return users.where((u) => u.role == role).toList();
  }

  // Obtiene tareas asignadas a un técnico específico
  static List<TaskModel> getTasksForTechnician(String userId) {
    return tasks.where((t) => t.assignedTo?.id == userId).toList();
  }

  // Obtiene tareas por estado
  static List<TaskModel> getTasksByStatus(TaskStatus status) {
    return tasks.where((t) => t.status == status).toList();
  }

  // Estadísticas generales para el dashboard admin
  static Map<String, int> getAdminStats() {
    return {
      'totalUsers': users.length,
      'activeUsers': users.where((u) => u.isActive).length,
      'inactiveUsers': users.where((u) => !u.isActive).length,
      'totalTechs': users.where((u) => u.role == AuthRole.technician).length,
      'totalAdmins': users.where((u) => u.role == AuthRole.admin).length,
      'pendingTasks': tasks.where((t) => t.status == TaskStatus.pending).length,
      'inProgressTasks': tasks.where((t) => t.status == TaskStatus.inProgress).length,
      'completedTasks': tasks.where((t) => t.status == TaskStatus.completed).length,
    };
  }
}
