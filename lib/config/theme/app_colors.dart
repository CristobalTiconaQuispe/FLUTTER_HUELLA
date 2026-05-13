import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Colores primarios y secundarios para la marca
  static const Color primary = Color(0xFF2563EB); // Azul profesional
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color secondary = Color(0xFF7C3AED); // Violeta acento
  static const Color accent = Color(0xFF06B6D4); // Cian para detalles

  // Estados semánticos
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Superficies (modo claro)
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color cardLight = Colors.white;
  static const Color backgroundLight = Color(0xFFF1F5F9);

  // Superficies (modo oscuro)
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF334155);
  static const Color backgroundDark = Color(0xFF0F172A);

  // Texto
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFFF8FAFC);

  // Roles - cada rol tiene un color distintivo
  static const Color roleAdmin = Color(0xFFEF4444);
  static const Color roleTech = Color(0xFF3B82F6);
  static const Color roleUser = Color(0xFF10B981);
}
