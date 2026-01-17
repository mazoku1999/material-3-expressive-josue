import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:kmeans_dominant_colors/kmeans_dominant_colors.dart';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:async';
import 'dart:math';

/// Sistema de temas completo que combina flex_color_scheme con temas personalizados
/// y soporte para generación dinámica desde imágenes
class TemaApp {
  // Colores principales (Material 3 semánticos)
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  // Colores secundarios
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;

  // Colores terciarios
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;

  // Colores de superficie
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color surfaceContainerHighest;
  final Color surfaceContainerHigh;
  final Color surfaceContainer;
  final Color surfaceContainerLow;
  final Color surfaceContainerLowest;

  // Colores de fondo
  final Color background;
  final Color onBackground;

  // Colores de estado
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;

  // Colores adicionales para la app
  final Color outline;
  final Color outlineVariant;
  final Color shadow;
  final Color scrim;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inversePrimary;

  final Color panelIzquierdo;
  final Color onPanelIzquierdo;
  final Color panelDerecho;
  final Color onPanelDerecho;

  // Colores personalizados para shapes (específicos de tu app)
  final Color shapeInfo;
  final Color shapeInfoVariant;
  final Color shapeAccent;
  final Color shapeHighlight;

  // Colores para botones/teclas
  final Color buttonDefault;
  final Color buttonPressed;
  final Color buttonText;
  final Color buttonTextPressed;

  // Colores para indicadores
  final Color indicatorActive;
  final Color indicatorInactive;
  final Color indicatorError;

  // Colores de acento adicionales
  final Color accent;
  final Color onAccent;

  // Nombre del tema
  final String nombre;

  // Brightness
  final Brightness brightness;

  const TemaApp({
    required this.nombre,
    this.brightness = Brightness.light,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.surfaceContainerHighest,
    required this.surfaceContainerHigh,
    required this.surfaceContainer,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.background,
    required this.onBackground,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.outline,
    required this.outlineVariant,
    required this.shadow,
    required this.scrim,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inversePrimary,
    required this.panelIzquierdo,
    required this.onPanelIzquierdo,
    required this.panelDerecho,
    required this.onPanelDerecho,
    required this.shapeInfo,
    required this.shapeInfoVariant,
    required this.shapeAccent,
    required this.shapeHighlight,
    required this.buttonDefault,
    required this.buttonPressed,
    required this.buttonText,
    required this.buttonTextPressed,
    required this.indicatorActive,
    required this.indicatorInactive,
    required this.indicatorError,
    required this.accent,
    required this.onAccent,
  });

  /// Genera un ColorScheme de Material 3 desde este tema
  ColorScheme toColorScheme() {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainerHighest,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainer: surfaceContainer,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainerLowest: surfaceContainerLowest,
      outline: outline,
      outlineVariant: outlineVariant,
      shadow: shadow,
      scrim: scrim,
      inverseSurface: inverseSurface,
      onInverseSurface: onInverseSurface,
      inversePrimary: inversePrimary,
    );
  }

  /// Genera un ThemeData completo usando flex_color_scheme
  ThemeData toThemeData() {
    return FlexThemeData.light(
      colorScheme: toColorScheme(),
      useMaterial3: true,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 10,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 10,
        useM2StyleDividerInM3: true,
        defaultRadius: 20.0,
      ),
    );
  }

  /// Extrae colores dominantes de una imagen usando K-Means (ejecutado en isolate)
  static Future<List<Color>> _extraerColoresKMeans(Uint8List imageBytes) async {
    final resultado = await compute(_procesarImagenEnIsolate, imageBytes);
    return resultado;
  }

  /// Función que se ejecuta en un isolate separado para extraer colores
  static List<Color> _procesarImagenEnIsolate(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('No se pudo decodificar la imagen');
      }

      final colores = KMeansDominantColors.extract(
        image: image,
        count: 5,
        maxIterations: 15,
      );

      return colores;
    } catch (e) {
      throw Exception('Error extrayendo colores: $e');
    }
  }

  /// Crea un tema desde una imagen usando kmeans_dominant_colors para colores vibrantes reales
  static Future<TemaApp> fromImage({
    required ImageProvider imageProvider,
    required String nombre,
    Brightness brightness = Brightness.light,
  }) async {
    Uint8List? imageBytes;

    // Obtener bytes de la imagen según el tipo de provider
    if (imageProvider is NetworkImage) {
      final response = await http.get(Uri.parse(imageProvider.url));
      if (response.statusCode == 200) {
        imageBytes = response.bodyBytes;
      }
    } else if (imageProvider is MemoryImage) {
      imageBytes = imageProvider.bytes;
    } else if (imageProvider is AssetImage) {
      // Para AssetImage necesitamos resolver y cargar
      final assetBundle = imageProvider.bundle;
      if (assetBundle != null) {
        final data = await assetBundle.load(imageProvider.assetName);
        imageBytes = data.buffer.asUint8List();
      }
    }

    if (imageBytes == null) {
      // Fallback a tema por defecto si no se puede cargar la imagen
      return TemaApp.casaDelPerreo();
    }

    // Extraer colores dominantes usando K-Means
    final colores = await _extraerColoresKMeans(imageBytes);

    if (colores.isEmpty) {
      return TemaApp.casaDelPerreo();
    }

    // Posición 0 = color primario (más dominante)
    // Posición 1 = color secundario
    // Posición 2 = color terciario
    final colorPrimario = colores[0];
    final colorSecundario = colores.length > 1 ? colores[1] : colorPrimario;
    final colorTerciario = colores.length > 2 ? colores[2] : colorSecundario;

    // Determinar el color de texto óptimo para cada color usando WCAG
    final Color textoSobrePrimario = colorTextoParaFondo(colorPrimario);
    final Color textoSobreSecundario = colorTextoParaFondo(colorSecundario);
    final Color textoSobreTerciario = colorTextoParaFondo(colorTerciario);

    final esClaro = brightness == Brightness.light;
    const blanco = Color(0xFFFFFFFF);
    const negro = Color(0xFF0A0A0A);

    // Crear variantes más claras y oscuras de los colores
    final hslPrim = HSLColor.fromColor(colorPrimario);
    final hslSec = HSLColor.fromColor(colorSecundario);
    final hslTer = HSLColor.fromColor(colorTerciario);

    // Containers = versiones más claras
    final Color primaryContainer = HSLColor.fromAHSL(
      1.0,
      hslPrim.hue,
      hslPrim.saturation * 0.6,
      0.85,
    ).toColor();

    final Color secondaryContainer = HSLColor.fromAHSL(
      1.0,
      hslSec.hue,
      hslSec.saturation * 0.6,
      0.85,
    ).toColor();

    final Color tertiaryContainer = HSLColor.fromAHSL(
      1.0,
      hslTer.hue,
      hslTer.saturation * 0.6,
      0.85,
    ).toColor();

    // Botón default = versión más oscura del primario
    final Color primarioOscuro = HSLColor.fromAHSL(
      1.0,
      hslPrim.hue,
      hslPrim.saturation,
      (hslPrim.lightness * 0.8).clamp(0.2, 0.6),
    ).toColor();

    return TemaApp(
      nombre: nombre,
      brightness: brightness,
      primary: colorPrimario,
      onPrimary: textoSobrePrimario,
      primaryContainer: primaryContainer,
      onPrimaryContainer: negro,
      secondary: colorSecundario,
      onSecondary: textoSobreSecundario,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: negro,
      tertiary: colorTerciario,
      onTertiary: textoSobreTerciario,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: negro,
      surface: esClaro ? blanco : const Color(0xFF1A1A2E),
      onSurface: esClaro ? negro : blanco,
      surfaceVariant: esClaro
          ? const Color(0xFFFAFAFA)
          : const Color(0xFF252542),
      onSurfaceVariant: esClaro
          ? const Color(0xFF404040)
          : const Color(0xFFB0B0B0),
      surfaceContainerHighest: esClaro
          ? const Color(0xFFF5F5F5)
          : const Color(0xFF3D3D5C),
      surfaceContainerHigh: esClaro
          ? const Color(0xFFF8F8F8)
          : const Color(0xFF2D2D4A),
      surfaceContainer: esClaro
          ? const Color(0xFFFAFAFA)
          : const Color(0xFF252542),
      surfaceContainerLow: esClaro
          ? const Color(0xFFFCFCFC)
          : const Color(0xFF1F1F36),
      surfaceContainerLowest: esClaro ? blanco : const Color(0xFF0F0F1A),
      background: colorPrimario,
      onBackground: textoSobrePrimario,
      error: const Color(0xFFEF4444),
      onError: blanco,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFFB91C1C),
      outline: esClaro ? const Color(0xFFD1D5DB) : const Color(0xFF4D4D6D),
      outlineVariant: esClaro
          ? const Color(0xFFE5E7EB)
          : const Color(0xFF3D3D5C),
      shadow: negro,
      scrim: negro,
      inverseSurface: esClaro ? negro : blanco,
      onInverseSurface: esClaro ? blanco : negro,
      inversePrimary: primarioOscuro,
      panelIzquierdo: esClaro ? blanco : const Color(0xFF1A1A2E),
      onPanelIzquierdo: esClaro ? negro : blanco,
      panelDerecho: colorPrimario,
      onPanelDerecho: textoSobrePrimario,
      shapeInfo: colorPrimario,
      shapeInfoVariant: secondaryContainer,
      shapeAccent: colorSecundario,
      shapeHighlight: colorTerciario,
      buttonDefault: primarioOscuro,
      buttonPressed: colorSecundario,
      buttonText: textoSobrePrimario,
      buttonTextPressed: textoSobreSecundario,
      indicatorActive: colorSecundario,
      indicatorInactive: secondaryContainer,
      indicatorError: const Color(0xFFEF4444),
      accent: colorTerciario,
      onAccent: textoSobreTerciario,
    );
  }

  /// Genera un ThemeData completo usando flex_color_scheme
  ThemeData toThemeDataDark() {
    return FlexThemeData.dark(
      colorScheme: toColorScheme(),
      useMaterial3: true,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 10,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 10,
        useM2StyleDividerInM3: true,
        defaultRadius: 20.0,
      ),
    );
  }

  /// Crea un tema desde un ColorScheme de Material 3
  factory TemaApp.fromColorScheme({
    required ColorScheme colorScheme,
    required String nombre,
    Color? panelIzquierdo,
    Color? onPanelIzquierdo,
    Color? panelDerecho,
    Color? onPanelDerecho,
    Color? shapeInfo,
    Color? shapeInfoVariant,
    Color? shapeAccent,
    Color? shapeHighlight,
    Color? buttonDefault,
    Color? buttonPressed,
    Color? buttonText,
    Color? buttonTextPressed,
    Color? indicatorActive,
    Color? indicatorInactive,
    Color? indicatorError,
    Color? accent,
    Color? onAccent,
  }) {
    final esClaro = colorScheme.brightness == Brightness.light;
    final panelIzqDefault = colorScheme.surface;
    final panelDerDefault = esClaro
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerLow;

    return TemaApp(
      nombre: nombre,
      brightness: colorScheme.brightness,
      primary: colorScheme.primary,
      onPrimary: colorScheme.onPrimary,
      primaryContainer: colorScheme.primaryContainer,
      onPrimaryContainer: colorScheme.onPrimaryContainer,
      secondary: colorScheme.secondary,
      onSecondary: colorScheme.onSecondary,
      secondaryContainer: colorScheme.secondaryContainer,
      onSecondaryContainer: colorScheme.onSecondaryContainer,
      tertiary: colorScheme.tertiary,
      onTertiary: colorScheme.onTertiary,
      tertiaryContainer: colorScheme.tertiaryContainer,
      onTertiaryContainer: colorScheme.onTertiaryContainer,
      surface: colorScheme.surface,
      onSurface: colorScheme.onSurface,
      surfaceVariant: colorScheme.surfaceContainerHighest,
      onSurfaceVariant: colorScheme.onSurfaceVariant,
      surfaceContainerHighest: colorScheme.surfaceContainerHighest,
      surfaceContainerHigh: colorScheme.surfaceContainerHigh,
      surfaceContainer: colorScheme.surfaceContainer,
      surfaceContainerLow: colorScheme.surfaceContainerLow,
      surfaceContainerLowest: colorScheme.surfaceContainerLowest,
      background: colorScheme.surface,
      onBackground: colorScheme.onSurface,
      error: colorScheme.error,
      onError: colorScheme.onError,
      errorContainer: colorScheme.errorContainer,
      onErrorContainer: colorScheme.onErrorContainer,
      outline: colorScheme.outline,
      outlineVariant: colorScheme.outlineVariant,
      shadow: colorScheme.shadow,
      scrim: colorScheme.scrim,
      inverseSurface: colorScheme.inverseSurface,
      onInverseSurface: colorScheme.onInverseSurface,
      inversePrimary: colorScheme.inversePrimary,
      panelIzquierdo: panelIzquierdo ?? panelIzqDefault,
      onPanelIzquierdo: onPanelIzquierdo ?? colorScheme.onSurface,
      panelDerecho: panelDerecho ?? panelDerDefault,
      onPanelDerecho: onPanelDerecho ?? colorScheme.onPrimaryContainer,
      shapeInfo: shapeInfo ?? colorScheme.primaryContainer,
      shapeInfoVariant: shapeInfoVariant ?? colorScheme.secondaryContainer,
      shapeAccent: shapeAccent ?? colorScheme.tertiary,
      shapeHighlight: shapeHighlight ?? colorScheme.tertiaryContainer,
      buttonDefault: buttonDefault ?? colorScheme.surfaceContainerHigh,
      buttonPressed: buttonPressed ?? colorScheme.primary,
      buttonText: buttonText ?? colorScheme.onSurface,
      buttonTextPressed: buttonTextPressed ?? colorScheme.onPrimary,
      indicatorActive: indicatorActive ?? colorScheme.primary,
      indicatorInactive:
          indicatorInactive ?? colorScheme.surfaceContainerHighest,
      indicatorError: indicatorError ?? colorScheme.error,
      accent: accent ?? colorScheme.tertiary,
      onAccent: onAccent ?? colorScheme.onTertiary,
    );
  }

  /// Crea un tema desde un FlexScheme predefinido
  factory TemaApp.fromFlexScheme({
    required FlexScheme scheme,
    required String nombre,
    Brightness brightness = Brightness.light,
  }) {
    final colorScheme = brightness == Brightness.light
        ? FlexThemeData.light(scheme: scheme, useMaterial3: true).colorScheme
        : FlexThemeData.dark(scheme: scheme, useMaterial3: true).colorScheme;

    return TemaApp.fromColorScheme(colorScheme: colorScheme, nombre: nombre);
  }

  /// Tema personalizado: Casa del Perreo (Verde Lima + Púrpura + Rosa)
  factory TemaApp.casaDelPerreo() {
    const verdeLima = Color(0xFFD4FF00);
    const verdeLimaOscuro = Color(0xFFB8E600);
    const purpura = Color(0xFF9333EA);
    const purpuraClaro = Color(0xFFC084FC);
    const rosa = Color(0xFFEC4899);
    const rosaClaro = Color(0xFFFBCFE8);
    const negro = Color(0xFF0A0A0A);
    const blanco = Color(0xFFFFFFFF);

    return TemaApp(
      nombre: 'Casa del Perreo',
      brightness: Brightness.light,
      primary: verdeLima,
      onPrimary: negro,
      primaryContainer: verdeLimaOscuro,
      onPrimaryContainer: negro,
      secondary: purpura,
      onSecondary: blanco,
      secondaryContainer: purpuraClaro,
      onSecondaryContainer: negro,
      tertiary: rosa,
      onTertiary: negro,
      tertiaryContainer: rosaClaro,
      onTertiaryContainer: negro,
      surface: blanco,
      onSurface: negro,
      surfaceVariant: const Color(0xFFFAFAFA),
      onSurfaceVariant: const Color(0xFF404040),
      surfaceContainerHighest: const Color(0xFFF5F5F5),
      surfaceContainerHigh: const Color(0xFFF8F8F8),
      surfaceContainer: const Color(0xFFFAFAFA),
      surfaceContainerLow: const Color(0xFFFCFCFC),
      surfaceContainerLowest: blanco,
      background: verdeLima,
      onBackground: negro,
      error: const Color(0xFFEF4444),
      onError: blanco,
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFFB91C1C),
      outline: const Color(0xFFD1D5DB),
      outlineVariant: const Color(0xFFE5E7EB),
      shadow: negro,
      scrim: negro,
      inverseSurface: negro,
      onInverseSurface: blanco,
      inversePrimary: verdeLimaOscuro,
      panelIzquierdo: blanco,
      onPanelIzquierdo: negro,
      panelDerecho: verdeLima,
      onPanelDerecho: negro,
      shapeInfo: verdeLima,
      shapeInfoVariant: rosaClaro,
      shapeAccent: purpura,
      shapeHighlight: const Color(0xFFFF4D94),
      buttonDefault: verdeLimaOscuro,
      buttonPressed: purpura,
      buttonText: negro,
      buttonTextPressed: blanco,
      indicatorActive: purpura,
      indicatorInactive: purpuraClaro,
      indicatorError: const Color(0xFFEF4444),
      accent: rosa,
      onAccent: negro,
    );
  }

  /// Tema oscuro: Neon Night
  factory TemaApp.neonNight() {
    const cian = Color(0xFF00F5FF);
    const magenta = Color(0xFFFF006E);
    const amarillo = Color(0xFFFFE600);
    const fondoOscuro = Color(0xFF0F0F1A);
    const superficieOscura = Color(0xFF1A1A2E);
    const blanco = Color(0xFFFFFFFF);
    const negro = Color(0xFF0A0A0A);

    return TemaApp(
      nombre: 'Neon Night',
      brightness: Brightness.dark,
      primary: cian,
      onPrimary: negro,
      primaryContainer: const Color(0xFF00C4CC),
      onPrimaryContainer: blanco,
      secondary: magenta,
      onSecondary: blanco,
      secondaryContainer: const Color(0xFFFF4D94),
      onSecondaryContainer: negro,
      tertiary: amarillo,
      onTertiary: negro,
      tertiaryContainer: const Color(0xFFFFF176),
      onTertiaryContainer: negro,
      surface: superficieOscura,
      onSurface: blanco,
      surfaceVariant: const Color(0xFF252542),
      onSurfaceVariant: const Color(0xFFB0B0B0),
      surfaceContainerHighest: const Color(0xFF3D3D5C),
      surfaceContainerHigh: const Color(0xFF2D2D4A),
      surfaceContainer: const Color(0xFF252542),
      surfaceContainerLow: const Color(0xFF1F1F36),
      surfaceContainerLowest: fondoOscuro,
      background: fondoOscuro,
      onBackground: blanco,
      error: const Color(0xFFFF4757),
      onError: blanco,
      errorContainer: const Color(0xFF5C1A1A),
      onErrorContainer: const Color(0xFFFFB4AB),
      outline: const Color(0xFF4D4D6D),
      outlineVariant: const Color(0xFF3D3D5C),
      shadow: negro,
      scrim: negro,
      inverseSurface: blanco,
      onInverseSurface: negro,
      inversePrimary: const Color(0xFF006B6B),
      panelIzquierdo: superficieOscura,
      onPanelIzquierdo: blanco,
      panelDerecho: fondoOscuro,
      onPanelDerecho: blanco,
      shapeInfo: cian,
      shapeInfoVariant: magenta,
      shapeAccent: amarillo,
      shapeHighlight: const Color(0xFFFF4D94),
      buttonDefault: const Color(0xFF252542),
      buttonPressed: cian,
      buttonText: blanco,
      buttonTextPressed: negro,
      indicatorActive: cian,
      indicatorInactive: const Color(0xFF3D3D5C),
      indicatorError: const Color(0xFFFF4757),
      accent: amarillo,
      onAccent: negro,
    );
  }

  /// Tema elegante: Midnight Purple
  factory TemaApp.midnightPurple() {
    return TemaApp.fromFlexScheme(
      scheme: FlexScheme.deepPurple,
      nombre: 'Midnight Purple',
    );
  }

  /// Tema tropical: Sunset Vibes
  factory TemaApp.sunsetVibes() {
    return TemaApp.fromFlexScheme(
      scheme: FlexScheme.mango,
      nombre: 'Sunset Vibes',
    );
  }

  /// Lista de todos los FlexScheme disponibles para selección
  static List<FlexScheme> get flexSchemesDisponibles => FlexScheme.values;

  /// Crea un tema personalizado desde un Map (útil para cargar desde API/JSON)
  factory TemaApp.fromMap(Map<String, dynamic> map) {
    Color parseColor(String? hex, Color defaultColor) {
      if (hex == null) return defaultColor;
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    }

    final defaultTheme = TemaApp.casaDelPerreo();

    return TemaApp(
      nombre: map['nombre'] ?? 'Personalizado',
      brightness: map['brightness'] == 'dark'
          ? Brightness.dark
          : Brightness.light,
      primary: parseColor(map['primary'], defaultTheme.primary),
      onPrimary: parseColor(map['onPrimary'], defaultTheme.onPrimary),
      primaryContainer: parseColor(
        map['primaryContainer'],
        defaultTheme.primaryContainer,
      ),
      onPrimaryContainer: parseColor(
        map['onPrimaryContainer'],
        defaultTheme.onPrimaryContainer,
      ),
      secondary: parseColor(map['secondary'], defaultTheme.secondary),
      onSecondary: parseColor(map['onSecondary'], defaultTheme.onSecondary),
      secondaryContainer: parseColor(
        map['secondaryContainer'],
        defaultTheme.secondaryContainer,
      ),
      onSecondaryContainer: parseColor(
        map['onSecondaryContainer'],
        defaultTheme.onSecondaryContainer,
      ),
      tertiary: parseColor(map['tertiary'], defaultTheme.tertiary),
      onTertiary: parseColor(map['onTertiary'], defaultTheme.onTertiary),
      tertiaryContainer: parseColor(
        map['tertiaryContainer'],
        defaultTheme.tertiaryContainer,
      ),
      onTertiaryContainer: parseColor(
        map['onTertiaryContainer'],
        defaultTheme.onTertiaryContainer,
      ),
      surface: parseColor(map['surface'], defaultTheme.surface),
      onSurface: parseColor(map['onSurface'], defaultTheme.onSurface),
      surfaceVariant: parseColor(
        map['surfaceVariant'],
        defaultTheme.surfaceVariant,
      ),
      onSurfaceVariant: parseColor(
        map['onSurfaceVariant'],
        defaultTheme.onSurfaceVariant,
      ),
      surfaceContainerHighest: parseColor(
        map['surfaceContainerHighest'],
        defaultTheme.surfaceContainerHighest,
      ),
      surfaceContainerHigh: parseColor(
        map['surfaceContainerHigh'],
        defaultTheme.surfaceContainerHigh,
      ),
      surfaceContainer: parseColor(
        map['surfaceContainer'],
        defaultTheme.surfaceContainer,
      ),
      surfaceContainerLow: parseColor(
        map['surfaceContainerLow'],
        defaultTheme.surfaceContainerLow,
      ),
      surfaceContainerLowest: parseColor(
        map['surfaceContainerLowest'],
        defaultTheme.surfaceContainerLowest,
      ),
      background: parseColor(map['background'], defaultTheme.background),
      onBackground: parseColor(map['onBackground'], defaultTheme.onBackground),
      error: parseColor(map['error'], defaultTheme.error),
      onError: parseColor(map['onError'], defaultTheme.onError),
      errorContainer: parseColor(
        map['errorContainer'],
        defaultTheme.errorContainer,
      ),
      onErrorContainer: parseColor(
        map['onErrorContainer'],
        defaultTheme.onErrorContainer,
      ),
      outline: parseColor(map['outline'], defaultTheme.outline),
      outlineVariant: parseColor(
        map['outlineVariant'],
        defaultTheme.outlineVariant,
      ),
      shadow: parseColor(map['shadow'], defaultTheme.shadow),
      scrim: parseColor(map['scrim'], defaultTheme.scrim),
      inverseSurface: parseColor(
        map['inverseSurface'],
        defaultTheme.inverseSurface,
      ),
      onInverseSurface: parseColor(
        map['onInverseSurface'],
        defaultTheme.onInverseSurface,
      ),
      inversePrimary: parseColor(
        map['inversePrimary'],
        defaultTheme.inversePrimary,
      ),
      panelIzquierdo: parseColor(
        map['panelIzquierdo'],
        defaultTheme.panelIzquierdo,
      ),
      onPanelIzquierdo: parseColor(
        map['onPanelIzquierdo'],
        defaultTheme.onPanelIzquierdo,
      ),
      panelDerecho: parseColor(map['panelDerecho'], defaultTheme.panelDerecho),
      onPanelDerecho: parseColor(
        map['onPanelDerecho'],
        defaultTheme.onPanelDerecho,
      ),
      shapeInfo: parseColor(map['shapeInfo'], defaultTheme.shapeInfo),
      shapeInfoVariant: parseColor(
        map['shapeInfoVariant'],
        defaultTheme.shapeInfoVariant,
      ),
      shapeAccent: parseColor(map['shapeAccent'], defaultTheme.shapeAccent),
      shapeHighlight: parseColor(
        map['shapeHighlight'],
        defaultTheme.shapeHighlight,
      ),
      buttonDefault: parseColor(
        map['buttonDefault'],
        defaultTheme.buttonDefault,
      ),
      buttonPressed: parseColor(
        map['buttonPressed'],
        defaultTheme.buttonPressed,
      ),
      buttonText: parseColor(map['buttonText'], defaultTheme.buttonText),
      buttonTextPressed: parseColor(
        map['buttonTextPressed'],
        defaultTheme.buttonTextPressed,
      ),
      indicatorActive: parseColor(
        map['indicatorActive'],
        defaultTheme.indicatorActive,
      ),
      indicatorInactive: parseColor(
        map['indicatorInactive'],
        defaultTheme.indicatorInactive,
      ),
      indicatorError: parseColor(
        map['indicatorError'],
        defaultTheme.indicatorError,
      ),
      accent: parseColor(map['accent'], defaultTheme.accent),
      onAccent: parseColor(map['onAccent'], defaultTheme.onAccent),
    );
  }

  /// Exporta el tema actual a un Map (útil para guardar en API/JSON)
  Map<String, String> toMap() {
    String colorToHex(Color color) =>
        '#${color.toARGB32().toRadixString(16).substring(2)}';

    return {
      'nombre': nombre,
      'brightness': brightness == Brightness.dark ? 'dark' : 'light',
      'primary': colorToHex(primary),
      'onPrimary': colorToHex(onPrimary),
      'primaryContainer': colorToHex(primaryContainer),
      'onPrimaryContainer': colorToHex(onPrimaryContainer),
      'secondary': colorToHex(secondary),
      'onSecondary': colorToHex(onSecondary),
      'secondaryContainer': colorToHex(secondaryContainer),
      'onSecondaryContainer': colorToHex(onSecondaryContainer),
      'tertiary': colorToHex(tertiary),
      'onTertiary': colorToHex(onTertiary),
      'tertiaryContainer': colorToHex(tertiaryContainer),
      'onTertiaryContainer': colorToHex(onTertiaryContainer),
      'surface': colorToHex(surface),
      'onSurface': colorToHex(onSurface),
      'surfaceVariant': colorToHex(surfaceVariant),
      'onSurfaceVariant': colorToHex(onSurfaceVariant),
      'background': colorToHex(background),
      'onBackground': colorToHex(onBackground),
      'error': colorToHex(error),
      'onError': colorToHex(onError),
      'panelIzquierdo': colorToHex(panelIzquierdo),
      'onPanelIzquierdo': colorToHex(onPanelIzquierdo),
      'panelDerecho': colorToHex(panelDerecho),
      'onPanelDerecho': colorToHex(onPanelDerecho),
      'shapeInfo': colorToHex(shapeInfo),
      'shapeInfoVariant': colorToHex(shapeInfoVariant),
      'shapeAccent': colorToHex(shapeAccent),
      'shapeHighlight': colorToHex(shapeHighlight),
      'buttonDefault': colorToHex(buttonDefault),
      'buttonPressed': colorToHex(buttonPressed),
      'buttonText': colorToHex(buttonText),
      'buttonTextPressed': colorToHex(buttonTextPressed),
      'indicatorActive': colorToHex(indicatorActive),
      'indicatorInactive': colorToHex(indicatorInactive),
      'indicatorError': colorToHex(indicatorError),
      'accent': colorToHex(accent),
      'onAccent': colorToHex(onAccent),
    };
  }

  /// Calcula el color de texto óptimo (blanco o negro) para un fondo dado
  /// usando el algoritmo de contraste WCAG 2.1
  static Color colorTextoParaFondo(Color fondo) {
    // Calcular luminancia relativa según WCAG 2.1
    final luminancia = _calcularLuminanciaWCAG(fondo);

    // El umbral óptimo según WCAG es ~0.179 para máximo contraste
    // Usamos 0.35 para mejor legibilidad en pantallas modernas
    return luminancia > 0.35
        ? const Color(0xFF0A0A0A)
        : const Color(0xFFFFFFFF);
  }

  /// Calcula la luminancia relativa según WCAG 2.1
  static double _calcularLuminanciaWCAG(Color color) {
    double r = color.red / 255.0;
    double g = color.green / 255.0;
    double b = color.blue / 255.0;

    // Aplicar corrección gamma
    r = r <= 0.03928 ? r / 12.92 : pow((r + 0.055) / 1.055, 2.4).toDouble();
    g = g <= 0.03928 ? g / 12.92 : pow((g + 0.055) / 1.055, 2.4).toDouble();
    b = b <= 0.03928 ? b / 12.92 : pow((b + 0.055) / 1.055, 2.4).toDouble();

    // Calcular luminancia relativa
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Calcula el ratio de contraste entre dos colores según WCAG 2.1
  static double ratioContraste(Color color1, Color color2) {
    final l1 = _calcularLuminanciaWCAG(color1);
    final l2 = _calcularLuminanciaWCAG(color2);

    final mayor = l1 > l2 ? l1 : l2;
    final menor = l1 > l2 ? l2 : l1;

    return (mayor + 0.05) / (menor + 0.05);
  }

  /// Verifica si el contraste entre dos colores cumple WCAG AA (4.5:1)
  static bool contrasteAAValido(Color fondo, Color texto) {
    return ratioContraste(fondo, texto) >= 4.5;
  }

  /// Verifica si el contraste entre dos colores cumple WCAG AAA (7:1)
  static bool contrasteAAAValido(Color fondo, Color texto) {
    return ratioContraste(fondo, texto) >= 7.0;
  }
}

/// Provider para el tema de la aplicación
class TemaAppProvider extends InheritedWidget {
  final TemaApp tema;
  final void Function(TemaApp) cambiarTema;

  const TemaAppProvider({
    super.key,
    required this.tema,
    required this.cambiarTema,
    required super.child,
  });

  static TemaAppProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TemaAppProvider>();
  }

  @override
  bool updateShouldNotify(TemaAppProvider oldWidget) {
    return tema != oldWidget.tema;
  }
}

/// Widget raíz que maneja el estado del tema de la aplicación
class TemaAppScope extends StatefulWidget {
  final TemaApp temaInicial;
  final Widget child;

  const TemaAppScope({
    super.key,
    required this.temaInicial,
    required this.child,
  });

  @override
  State<TemaAppScope> createState() => _TemaAppScopeState();
}

class _TemaAppScopeState extends State<TemaAppScope> {
  late TemaApp _temaActual;

  @override
  void initState() {
    super.initState();
    _temaActual = widget.temaInicial;
  }

  void _cambiarTema(TemaApp nuevoTema) {
    setState(() {
      _temaActual = nuevoTema;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TemaAppProvider(
      tema: _temaActual,
      cambiarTema: _cambiarTema,
      child: widget.child,
    );
  }
}

/// Extensión para acceder al tema fácilmente desde el contexto
extension TemaAppExtension on BuildContext {
  TemaApp get tema => TemaAppProvider.of(this)?.tema ?? TemaApp.casaDelPerreo();
  void cambiarTema(TemaApp nuevoTema) =>
      TemaAppProvider.of(this)?.cambiarTema(nuevoTema);

  /// Carga un tema desde una imagen
  Future<void> cargarTemaDesdeImagen(
    ImageProvider imageProvider, {
    String nombre = 'Desde Imagen',
  }) async {
    final nuevoTema = await TemaApp.fromImage(
      imageProvider: imageProvider,
      nombre: nombre,
    );
    cambiarTema(nuevoTema);
  }
}
