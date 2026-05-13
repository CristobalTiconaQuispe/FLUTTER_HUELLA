// Enum para los roles de usuario.
// Usamos un enum en lugar de strings sueltos para tener type-safety
// y evitar errores por typos.
enum AuthRole {
  admin('Administrador', 'Gestiona todo el sistema'),
  technician('Técnico', 'Gestiona tareas y actividades'),
  user('Usuario', 'Visualiza sus solicitudes');

  final String displayName;
  final String description;

  const AuthRole(this.displayName, this.description);

  // Método de fábrica para obtener un rol desde un string (útil al leer de JSON)
  static AuthRole fromString(String value) {
    return AuthRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AuthRole.user,
    );
  }
}
