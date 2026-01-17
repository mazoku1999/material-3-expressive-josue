import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:m3_expressive_shapes/m3_expressive_shapes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../tema/tema_app.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';

class PantallaAjustes extends StatefulWidget {
  const PantallaAjustes({super.key});

  @override
  State<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends State<PantallaAjustes> {
  bool _cargandoTema = false;
  String? _imagenSeleccionadaPath;
  Uint8List? _imagenBytes;
  String? _urlImagen;

  Future<void> _seleccionarImagen() async {
    try {
      if (kIsWeb) {
        final resultado = await FilePicker.platform.pickFiles(
          type: FileType.image,
          withData: true,
        );

        if (resultado != null && resultado.files.single.bytes != null) {
          setState(() {
            _imagenBytes = resultado.files.single.bytes;
            _imagenSeleccionadaPath = resultado.files.single.name;
          });
          await _generarTemaDesdeImagen();
        }
      } else {
        final picker = ImagePicker();
        final imagen = await picker.pickImage(source: ImageSource.gallery);

        if (imagen != null) {
          setState(() {
            _imagenSeleccionadaPath = imagen.path;
          });
          await _generarTemaDesdeImagen();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: context.tema.error,
          ),
        );
      }
    }
  }

  Future<void> _generarTemaDesdeImagen() async {
    if (_imagenSeleccionadaPath == null &&
        _imagenBytes == null &&
        _urlImagen == null)
      return;

    setState(() => _cargandoTema = true);

    try {
      ImageProvider imageProvider;

      if (_urlImagen != null) {
        imageProvider = NetworkImage(_urlImagen!);
      } else if (_imagenBytes != null) {
        imageProvider = MemoryImage(_imagenBytes!);
      } else {
        imageProvider = FileImage(File(_imagenSeleccionadaPath!));
      }

      final nuevoTema = await TemaApp.fromImage(
        imageProvider: imageProvider,
        nombre: 'Tema Personalizado',
      );

      if (mounted) {
        context.cambiarTema(nuevoTema);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tema aplicado desde imagen'),
            backgroundColor: nuevoTema.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar tema: $e'),
            backgroundColor: context.tema.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _cargandoTema = false);
      }
    }
  }

  Future<void> _generarTemaDesdeUrl() async {
    final controller = TextEditingController();
    final tema = context.tema;

    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: tema.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Ingresar URL de imagen',
          style: GoogleFonts.bangers(color: tema.onSurface, fontSize: 24),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'https://ejemplo.com/imagen.jpg',
            hintStyle: TextStyle(color: tema.onSurface.withOpacity(0.5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: tema.surfaceContainerLow,
          ),
          style: TextStyle(color: tema.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: TextStyle(color: tema.secondary)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: FilledButton.styleFrom(
              backgroundColor: tema.primary,
              foregroundColor: tema.onPrimary,
            ),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );

    if (url != null && url.isNotEmpty) {
      setState(() {
        _urlImagen = url;
        _imagenSeleccionadaPath = null;
        _imagenBytes = null;
      });
      await _generarTemaDesdeImagen();
    }
  }

  void _seleccionarTemaPredefinido(TemaApp tema) {
    context.cambiarTema(tema);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tema "${tema.nombre}" aplicado'),
        backgroundColor: tema.primary,
      ),
    );
  }

  void _seleccionarFlexScheme(FlexScheme scheme) {
    final tema = TemaApp.fromFlexScheme(scheme: scheme, nombre: scheme.name);
    context.cambiarTema(tema);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tema "${scheme.name}" aplicado'),
        backgroundColor: tema.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.tema;
    final esMovil = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: tema.background,
      appBar: AppBar(
        backgroundColor: tema.surface,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: tema.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.palette_rounded, color: tema.primary, size: 24),
            const SizedBox(width: 12),
            Text(
              'Ajustes de Tema',
              style: GoogleFonts.bangers(
                fontSize: 24,
                color: tema.onSurface,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(esMovil ? 16 : 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sección: Generar desde imagen
              _construirSeccion(
                tema: tema,
                titulo: 'Generar desde Imagen',
                icono: Icons.image_rounded,
                child: Column(
                  children: [
                    if (_imagenBytes != null ||
                        _imagenSeleccionadaPath != null ||
                        _urlImagen != null)
                      Container(
                        height: 150,
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(
                            image: _urlImagen != null
                                ? NetworkImage(_urlImagen!)
                                : _imagenBytes != null
                                ? MemoryImage(_imagenBytes!)
                                : FileImage(File(_imagenSeleccionadaPath!))
                                      as ImageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                    Row(
                      children: [
                        Expanded(
                          child: _BotonAccion(
                            tema: tema,
                            icono: Icons.photo_library_rounded,
                            texto: 'Galería',
                            onPressed: _cargandoTema
                                ? null
                                : _seleccionarImagen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BotonAccion(
                            tema: tema,
                            icono: Icons.link_rounded,
                            texto: 'URL',
                            onPressed: _cargandoTema
                                ? null
                                : _generarTemaDesdeUrl,
                            esSecundario: true,
                          ),
                        ),
                      ],
                    ),

                    if (_cargandoTema)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: tema.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Generando tema...',
                              style: GoogleFonts.spaceGrotesk(
                                color: tema.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Temas predefinidos personalizados
              _construirSeccion(
                tema: tema,
                titulo: 'Temas Personalizados',
                icono: Icons.auto_awesome_rounded,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _TarjetaTema(
                      tema: tema,
                      temaSeleccionar: TemaApp.casaDelPerreo(),
                      onTap: () =>
                          _seleccionarTemaPredefinido(TemaApp.casaDelPerreo()),
                    ),
                    _TarjetaTema(
                      tema: tema,
                      temaSeleccionar: TemaApp.neonNight(),
                      onTap: () =>
                          _seleccionarTemaPredefinido(TemaApp.neonNight()),
                    ),
                    _TarjetaTema(
                      tema: tema,
                      temaSeleccionar: TemaApp.midnightPurple(),
                      onTap: () =>
                          _seleccionarTemaPredefinido(TemaApp.midnightPurple()),
                    ),
                    _TarjetaTema(
                      tema: tema,
                      temaSeleccionar: TemaApp.sunsetVibes(),
                      onTap: () =>
                          _seleccionarTemaPredefinido(TemaApp.sunsetVibes()),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sección: Flex Color Schemes
              _construirSeccion(
                tema: tema,
                titulo: 'Flex Color Schemes',
                icono: Icons.color_lens_rounded,
                child: SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: FlexScheme.values.length,
                    itemBuilder: (context, index) {
                      final scheme = FlexScheme.values[index];
                      final schemeColors = FlexThemeData.light(
                        scheme: scheme,
                        useMaterial3: true,
                      ).colorScheme;

                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => _seleccionarFlexScheme(scheme),
                          child: Container(
                            width: 90,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: schemeColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: schemeColors.outline.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: schemeColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: schemeColors.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: schemeColors.tertiary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  scheme.name,
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 10,
                                    color: schemeColors.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Información del tema actual
              _construirSeccion(
                tema: tema,
                titulo: 'Tema Actual: ${tema.nombre}',
                icono: Icons.info_rounded,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ChipColor(
                      label: 'Primary',
                      color: tema.primary,
                      tema: tema,
                    ),
                    _ChipColor(
                      label: 'Secondary',
                      color: tema.secondary,
                      tema: tema,
                    ),
                    _ChipColor(
                      label: 'Tertiary',
                      color: tema.tertiary,
                      tema: tema,
                    ),
                    _ChipColor(
                      label: 'Panel Izq',
                      color: tema.panelIzquierdo,
                      tema: tema,
                    ),
                    _ChipColor(
                      label: 'Panel Der',
                      color: tema.panelDerecho,
                      tema: tema,
                    ),
                    _ChipColor(label: 'Accent', color: tema.accent, tema: tema),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirSeccion({
    required TemaApp tema,
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tema.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tema.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: tema.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titulo,
                  style: GoogleFonts.bangers(
                    fontSize: 20,
                    color: tema.onSurface,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _BotonAccion extends StatelessWidget {
  final TemaApp tema;
  final IconData icono;
  final String texto;
  final VoidCallback? onPressed;
  final bool esSecundario;

  const _BotonAccion({
    required this.tema,
    required this.icono,
    required this.texto,
    required this.onPressed,
    this.esSecundario = false,
  });

  @override
  Widget build(BuildContext context) {
    final fondo = esSecundario ? tema.secondary : tema.primary;
    final textoColor = esSecundario ? tema.onSecondary : tema.onPrimary;

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: onPressed == null ? fondo.withOpacity(0.5) : fondo,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: textoColor, size: 20),
            const SizedBox(width: 8),
            Text(
              texto,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textoColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaTema extends StatelessWidget {
  final TemaApp tema;
  final TemaApp temaSeleccionar;
  final VoidCallback onTap;

  const _TarjetaTema({
    required this.tema,
    required this.temaSeleccionar,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: temaSeleccionar.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: tema.nombre == temaSeleccionar.nombre
                ? tema.primary
                : tema.outline.withOpacity(0.3),
            width: tema.nombre == temaSeleccionar.nombre ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: temaSeleccionar.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: temaSeleccionar.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: temaSeleccionar.tertiary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              temaSeleccionar.nombre,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: temaSeleccionar.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipColor extends StatelessWidget {
  final String label;
  final Color color;
  final TemaApp tema;

  const _ChipColor({
    required this.label,
    required this.color,
    required this.tema,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _getContrastColor(color),
        ),
      ),
    );
  }

  Color _getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
