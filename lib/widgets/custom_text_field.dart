import 'package:flutter/material.dart';

// Widget de campo de texto reutilizable.
// Centraliza la apariencia de todos los inputs del formulario.
// Ventajas:
// - Consistencia visual en toda la app
// - Fácil de modificar globalmente
// - Validación visual integrada
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final bool obscureText;
  final String? errorText;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.obscureText = false,
    this.errorText,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
        errorText: errorText,
        // Animación nativa de Flutter para el label
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
    );
  }
}
