import 'package:flutter/material.dart';

/// Fuente única de verdad para la paleta y los estilos de descuidaU.
///
/// Toda pantalla o widget debe consumir [AppTheme] en lugar de declarar
/// colores propios, de modo que un cambio de identidad visual se aplique
/// en un solo archivo.
abstract final class AppTheme {
  // --- Identidad de marca -------------------------------------------------
  static const Color primario = Color(0xFF1B5E20);
  static const Color secundario = Color(0xFF2E7D32);
  static const Color acento = Color(0xFF00897B);

  // --- Superficies --------------------------------------------------------
  static const Color fondo = Color(0xFFF2F7F4);
  static const Color superficieTarjeta = Color(0xFFF5F7F6);
  static const Color indicador = Color(0xFFC8E6C9);

  // --- Estados del objeto -------------------------------------------------
  static const Color perdido = Color(0xFFD84315);
  static const Color perdidoFondo = Color(0xFFFBE9E7);
  static const Color encontrado = Color(0xFF1B5E20);
  static const Color encontradoFondo = Color(0xFFE8F5E9);
  static const Color devuelto = Color(0xFF546E7A);
  static const Color devueltoFondo = Color(0xFFECEFF1);
  static const Color vigenteFondo = Color(0xFFE0F2F1);

  /// `ThemeData` global de la aplicación (Material 3).
  static ThemeData get claro {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: primario),
      appBarTheme: const AppBarTheme(
        backgroundColor: primario,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
    );
  }
}
