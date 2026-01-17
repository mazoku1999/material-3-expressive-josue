// import 'package:flutter/material.dart';

// /// Clase que maneja los colores de la aplicación de forma global.
// /// Puedes cambiar estos colores manualmente o cargarlos dinámicamente.
// class ColoresApp {
//   // Colores principales
//   static Color verdeLima = const Color(0xFFD4FF00);
//   static Color verdeLimaOscuro = const Color(0xFFB8E600);
//   static Color purpura = const Color(0xFF9333EA);
//   static Color purpuraClaro = const Color(0xFFC084FC);
  
//   // Colores de acento
//   static Color rosa = const Color(0xFFEC4899);
//   static Color rosaClaro = const Color(0xFFFBCFE8);
  
//   // Colores neutros
//   static Color blancoPuro = const Color(0xFFFFFFFF);
//   static Color blanco = const Color(0xFFFAFAFA);
//   static Color negro = const Color(0xFF0A0A0A);
  
//   // Colores de estado
//   static Color error = const Color(0xFFEF4444);
//   static Color exito = const Color(0xFF22C55E);
  
//   /// Método para actualizar todos los colores dinámicamente
//   static void actualizarColores({
//     Color? nuevoVerdeLima,
//     Color? nuevoVerdeLimaOscuro,
//     Color? nuevoPurpura,
//     Color? nuevoPurpuraClaro,
//     Color? nuevoRosa,
//     Color? nuevoRosaClaro,
//     Color? nuevoBlancoPuro,
//     Color? nuevoBlanco,
//     Color? nuevoNegro,
//     Color? nuevoError,
//     Color? nuevoExito,
//   }) {
//     if (nuevoVerdeLima != null) verdeLima = nuevoVerdeLima;
//     if (nuevoVerdeLimaOscuro != null) verdeLimaOscuro = nuevoVerdeLimaOscuro;
//     if (nuevoPurpura != null) purpura = nuevoPurpura;
//     if (nuevoPurpuraClaro != null) purpuraClaro = nuevoPurpuraClaro;
//     if (nuevoRosa != null) rosa = nuevoRosa;
//     if (nuevoRosaClaro != null) rosaClaro = nuevoRosaClaro;
//     if (nuevoBlancoPuro != null) blancoPuro = nuevoBlancoPuro;
//     if (nuevoBlanco != null) blanco = nuevoBlanco;
//     if (nuevoNegro != null) negro = nuevoNegro;
//     if (nuevoError != null) error = nuevoError;
//     if (nuevoExito != null) exito = nuevoExito;
//   }
  
//   /// Resetea los colores a los valores por defecto
//   static void resetearColores() {
//     verdeLima = const Color(0xFFD4FF00);
//     verdeLimaOscuro = const Color(0xFFB8E600);
//     purpura = const Color(0xFF9333EA);
//     purpuraClaro = const Color(0xFFC084FC);
//     rosa = const Color(0xFFEC4899);
//     rosaClaro = const Color(0xFFFBCFE8);
//     blancoPuro = const Color(0xFFFFFFFF);
//     blanco = const Color(0xFFFAFAFA);
//     negro = const Color(0xFF0A0A0A);
//     error = const Color(0xFFEF4444);
//     exito = const Color(0xFF22C55E);
//   }
  
//   /// Carga colores desde un Map (útil para cargar desde API o JSON)
//   static void cargarDesdeMap(Map<String, dynamic> colores) {
//     if (colores['verdeLima'] != null) {
//       verdeLima = Color(colores['verdeLima']);
//     }
//     if (colores['verdeLimaOscuro'] != null) {
//       verdeLimaOscuro = Color(colores['verdeLimaOscuro']);
//     }
//     if (colores['purpura'] != null) {
//       purpura = Color(colores['purpura']);
//     }
//     if (colores['purpuraClaro'] != null) {
//       purpuraClaro = Color(colores['purpuraClaro']);
//     }
//     if (colores['rosa'] != null) {
//       rosa = Color(colores['rosa']);
//     }
//     if (colores['rosaClaro'] != null) {
//       rosaClaro = Color(colores['rosaClaro']);
//     }
//     if (colores['blancoPuro'] != null) {
//       blancoPuro = Color(colores['blancoPuro']);
//     }
//     if (colores['blanco'] != null) {
//       blanco = Color(colores['blanco']);
//     }
//     if (colores['negro'] != null) {
//       negro = Color(colores['negro']);
//     }
//     if (colores['error'] != null) {
//       error = Color(colores['error']);
//     }
//     if (colores['exito'] != null) {
//       exito = Color(colores['exito']);
//     }
//   }
  
//   /// Exporta los colores actuales a un Map
//   static Map<String, int> exportarAMap() {
//     return {
//       'verdeLima': verdeLima.value,
//       'verdeLimaOscuro': verdeLimaOscuro.value,
//       'purpura': purpura.value,
//       'purpuraClaro': purpuraClaro.value,
//       'rosa': rosa.value,
//       'rosaClaro': rosaClaro.value,
//       'blancoPuro': blancoPuro.value,
//       'blanco': blanco.value,
//       'negro': negro.value,
//       'error': error.value,
//       'exito': exito.value,
//     };
//   }
// }
