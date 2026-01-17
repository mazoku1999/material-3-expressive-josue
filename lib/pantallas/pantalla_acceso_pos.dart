import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:m3_expressive_shapes/m3_expressive_shapes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:m3_expressive_shapes/shapes/_shapes.dart';
import 'dart:math' as math;
import '../tema/tema_app.dart';
import 'pantalla_ajustes.dart';

class PantallaAccesoPOS extends StatefulWidget {
  final String nombreEvento;
  final String? imagenEvento;
  final String codigoCorrecto;
  final VoidCallback? alAcceder;
  final String? fechaEvento;
  final String? lugarEvento;
  final String? numeroBarra;
  final String? nombreBarra;

  const PantallaAccesoPOS({
    super.key,
    required this.nombreEvento,
    this.imagenEvento,
    this.codigoCorrecto = '1234',
    this.alAcceder,
    this.fechaEvento,
    this.lugarEvento,
    this.numeroBarra,
    this.nombreBarra,
  });

  @override
  State<PantallaAccesoPOS> createState() => _PantallaAccesoPOSState();
}

class _PantallaAccesoPOSState extends State<PantallaAccesoPOS>
    with TickerProviderStateMixin {
  String _codigoIngresado = '';
  bool _codigoIncorrecto = false;
  late AnimationController _controladorShake;
  late Animation<double> _animacionShake;
  late AnimationController _controladorExito;
  late Animation<double> _animacionExito;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controladorShake = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animacionShake = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controladorShake, curve: Curves.elasticIn),
    );

    _controladorExito = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animacionExito = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controladorExito, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controladorShake.dispose();
    _controladorExito.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _manejarTecla(KeyEvent event) {
    if (event is KeyDownEvent) {
      final tecla = event.logicalKey.keyLabel;
      if (RegExp(r'^[0-9]$').hasMatch(tecla)) {
        _agregarDigito(tecla);
      } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
        _borrarDigito();
      }
    }
  }

  void _agregarDigito(String digito) {
    if (_codigoIngresado.length < 4) {
      HapticFeedback.lightImpact();
      setState(() {
        _codigoIngresado += digito;
        _codigoIncorrecto = false;
      });

      if (_codigoIngresado.length == 4) {
        _verificarCodigo();
      }
    }
  }

  void _borrarDigito() {
    if (_codigoIngresado.isNotEmpty) {
      HapticFeedback.selectionClick();
      setState(() {
        _codigoIngresado = _codigoIngresado.substring(
          0,
          _codigoIngresado.length - 1,
        );
        _codigoIncorrecto = false;
      });
    }
  }

  void _verificarCodigo() {
    if (_codigoIngresado == widget.codigoCorrecto) {
      HapticFeedback.heavyImpact();
      _controladorExito.forward().then((_) {
        widget.alAcceder?.call();
      });
    } else {
      HapticFeedback.vibrate();
      setState(() => _codigoIncorrecto = true);
      _controladorShake.forward().then((_) {
        _controladorShake.reset();
        Future.delayed(const Duration(milliseconds: 300), () {
          setState(() => _codigoIngresado = '');
        });
      });
    }
  }

  void _irAAjustes() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PantallaAjustes()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 600;
    final tema = context.tema;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _manejarTecla,
      child: Scaffold(
        backgroundColor: tema.background,
        body: SafeArea(
          child: esMovil
              ? _construirLayoutMovil(tema)
              : _construirLayoutEscritorio(tema),
        ),
      ),
    );
  }

  Widget _construirLayoutMovil(TemaApp tema) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final alturaDisponible = constraints.maxHeight;
        final escala = (alturaDisponible / 700).clamp(0.6, 1.2);

        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(24 * escala),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _construirEncabezado(tema, escala),
                  SizedBox(height: 40 * escala),
                  _construirIndicadoresPIN(tema, escala),
                  SizedBox(height: 40 * escala),
                  _construirTecladoNumerico(tema, escala),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _construirLayoutEscritorio(TemaApp tema) {
    return Row(
      children: [
        Expanded(flex: 5, child: _construirPanelImagenM3(tema)),
        Expanded(
          flex: 4,
          child: Container(
            color: tema.panelDerecho,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final alturaDisponible = constraints.maxHeight;
                final escala = (alturaDisponible / 700).clamp(0.5, 1.2);

                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.all(32 * escala),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _construirEncabezado(tema, escala),
                          SizedBox(height: 48 * escala),
                          _construirIndicadoresPIN(tema, escala),
                          SizedBox(height: 48 * escala),
                          _construirTecladoNumerico(tema, escala),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirPanelImagenM3(TemaApp tema) {
    final urlImagen =
        widget.imagenEvento ??
        'https://pub-00b9ccdc3c6c4ee09c1f22d6473839f5.r2.dev/Captura%20de%20pantalla%202026-01-16%20a%20la(s)%204.47.39%E2%80%AFp.m..png';

    return Container(
      color: tema.panelIzquierdo,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final alturaDisponible = constraints.maxHeight;
          final anchoDisponible = constraints.maxWidth;
          final escala = (alturaDisponible / 800).clamp(0.5, 1.2);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Shape central con imagen
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 40 * escala,
                    vertical: 60 * escala,
                  ),
                  child: Container(
                    width: anchoDisponible * 0.8,
                    height: alturaDisponible * 0.7,
                    decoration: ShapeDecoration(
                      shape: RoundedPolygonBorder(
                        polygon: MaterialShapes.ghostish,
                      ),
                      image: DecorationImage(
                        image: NetworkImage(urlImagen),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              // Shape info: Fecha
              Positioned(
                top: 20 * escala,
                left: 20 * escala,
                child: _ShapeInfoWidget(
                  polygon: MaterialShapes.flower,
                  color: tema.shapeInfo,
                  icono: Icons.calendar_today_rounded,
                  titulo: 'Fecha',
                  valor: widget.fechaEvento ?? '24 Ene 2026',
                  ancho: 140 * escala,
                  alto: 140 * escala,
                  escala: escala,
                ),
              ),
              // Shape info: Lugar
              Positioned(
                top: 30 * escala,
                right: 20 * escala,
                child: _ShapeInfoWidget(
                  polygon: MaterialShapes.cookie6,
                  color: tema.accent,
                  icono: Icons.location_on_rounded,
                  titulo: 'Lugar',
                  valor: widget.lugarEvento ?? 'Sonilum Plaza',
                  ancho: 130 * escala,
                  alto: 130 * escala,
                  escala: escala,
                ),
              ),
              // Shape info: Número de barra
              Positioned(
                left: 15 * escala,
                bottom: 180 * escala,
                child: _ShapeInfoWidget(
                  polygon: MaterialShapes.gem,
                  color: tema.shapeInfoVariant,
                  icono: Icons.tag_rounded,
                  titulo: 'Barra',
                  valor: widget.numeroBarra ?? '#03',
                  ancho: 100 * escala,
                  alto: 100 * escala,
                  escala: escala,
                ),
              ),
              // Shape info: Nombre de barra
              Positioned(
                right: 15 * escala,
                bottom: 160 * escala,
                child: _ShapeInfoWidget(
                  polygon: MaterialShapes.softBurst,
                  color: tema.shapeAccent,
                  icono: Icons.local_bar_rounded,
                  titulo: 'Nombre',
                  valor: widget.nombreBarra ?? 'VIP Zone',
                  ancho: 120 * escala,
                  alto: 120 * escala,
                  escala: escala,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Builder(
                  builder: (context) {
                    final colorFondoBarra = tema.shapeHighlight;
                    final colorTextoBarra = tema.onPanelIzquierdo;
                    final colorTextoIconoCel = TemaApp.colorTextoParaFondo(
                      tema.primary,
                    );
                    final colorTextoIconoPos = TemaApp.colorTextoParaFondo(
                      tema.secondary,
                    );

                    return Container(
                      height: 80 * escala,
                      decoration: ShapeDecoration(
                        color: colorFondoBarra,
                        shape: RoundedPolygonBorder(
                          polygon: MaterialShapes.slanted,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20 * escala,
                          vertical: 12 * escala,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52 * escala,
                              height: 52 * escala,
                              decoration: ShapeDecoration(
                                color: tema.primary,
                                shape: RoundedPolygonBorder(
                                  polygon: MaterialShapes.sunny,
                                ),
                              ),
                              child: Icon(
                                Icons.celebration_rounded,
                                color: colorTextoIconoCel,
                                size: 26 * escala,
                              ),
                            ),
                            SizedBox(width: 16 * escala),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.nombreEvento,
                                      style: GoogleFonts.bangers(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: colorTextoBarra,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    Text(
                                      'Terminal POS',
                                      style: GoogleFonts.spaceGrotesk(
                                        fontSize: 12,
                                        color: colorTextoBarra.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: 44 * escala,
                              height: 44 * escala,
                              decoration: ShapeDecoration(
                                color: tema.secondary,
                                shape: RoundedPolygonBorder(
                                  polygon: MaterialShapes.gem,
                                ),
                              ),
                              child: Icon(
                                Icons.point_of_sale_rounded,
                                color: colorTextoIconoPos,
                                size: 22 * escala,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _construirEncabezado(TemaApp tema, [double escala = 1.0]) {
    final colorTexto = tema.onPanelDerecho;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60 * escala,
          height: 60 * escala,
          decoration: ShapeDecoration(
            color: tema.secondary,
            shape: RoundedPolygonBorder(polygon: MaterialShapes.cookie6),
          ),
          child: Icon(
            Icons.lock_rounded,
            size: 28 * escala,
            color: tema.onSecondary,
          ),
        ),
        SizedBox(width: 16 * escala),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Acceso POS',
              style: GoogleFonts.bangers(
                fontSize: 32 * escala,
                fontWeight: FontWeight.bold,
                color: colorTexto,
                letterSpacing: 2,
              ),
            ),
            Text(
              'Ingresa tu código de 4 dígitos',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14 * escala,
                color: colorTexto.withOpacity(0.7),
              ),
            ),
          ],
        ),
        SizedBox(width: 16 * escala),
        GestureDetector(
          onTap: _irAAjustes,
          child: Container(
            width: 50 * escala,
            height: 50 * escala,
            decoration: ShapeDecoration(
              color: tema.surfaceContainerHigh,
              shape: RoundedPolygonBorder(polygon: MaterialShapes.gem),
            ),
            child: Icon(
              Icons.settings_rounded,
              size: 24 * escala,
              color: tema.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirIndicadoresPIN(TemaApp tema, [double escala = 1.0]) {
    return AnimatedBuilder(
      animation: _animacionShake,
      builder: (context, child) {
        final offsetX = _codigoIncorrecto
            ? math.sin(_animacionShake.value * math.pi * 4) * 10
            : 0.0;

        return Transform.translate(offset: Offset(offsetX, 0), child: child);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (index) {
          final estaLleno = index < _codigoIngresado.length;
          return _IndicadorPINM3(
            tema: tema,
            estaLleno: estaLleno,
            esIncorrecto: _codigoIncorrecto,
            indice: index,
            escala: escala,
          );
        }),
      ),
    );
  }

  Widget _construirTecladoNumerico(TemaApp tema, [double escala = 1.0]) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _TeclaNumericaM3(
              tema: tema,
              digito: '1',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '2',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '3',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _TeclaNumericaM3(
              tema: tema,
              digito: '4',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '5',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '6',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _TeclaNumericaM3(
              tema: tema,
              digito: '7',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '8',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaNumericaM3(
              tema: tema,
              digito: '9',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 88 * escala),
            _TeclaNumericaM3(
              tema: tema,
              digito: '0',
              alPresionar: _agregarDigito,
              escala: escala,
            ),
            _TeclaBorrarM3(
              tema: tema,
              alPresionar: _borrarDigito,
              escala: escala,
            ),
          ],
        ),
      ],
    );
  }
}

class _ShapeInfoWidget extends StatelessWidget {
  final RoundedPolygon polygon;
  final Color color;
  final IconData icono;
  final String titulo;
  final String valor;
  final double ancho;
  final double alto;
  final double escala;

  const _ShapeInfoWidget({
    required this.polygon,
    required this.color,
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.ancho,
    required this.alto,
    required this.escala,
  });

  @override
  Widget build(BuildContext context) {
    final colorTexto = TemaApp.colorTextoParaFondo(color);

    return Container(
      width: ancho,
      height: alto,
      decoration: ShapeDecoration(
        color: color,
        shape: RoundedPolygonBorder(polygon: polygon),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, color: colorTexto, size: 20 * escala),
          SizedBox(height: 4 * escala),
          Text(
            titulo,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10 * escala,
              color: colorTexto.withOpacity(0.7),
            ),
          ),
          Text(
            valor,
            style: GoogleFonts.bangers(
              fontSize: 14 * escala,
              color: colorTexto,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _IndicadorPINM3 extends StatelessWidget {
  final TemaApp tema;
  final bool estaLleno;
  final bool esIncorrecto;
  final int indice;
  final double escala;

  const _IndicadorPINM3({
    required this.tema,
    required this.estaLleno,
    required this.esIncorrecto,
    required this.indice,
    required this.escala,
  });

  @override
  Widget build(BuildContext context) {
    final color = esIncorrecto
        ? tema.indicatorError
        : (estaLleno ? tema.indicatorActive : tema.indicatorInactive);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      width: 24 * escala,
      height: 24 * escala,
      margin: EdgeInsets.symmetric(horizontal: 10 * escala),
      decoration: ShapeDecoration(
        color: color,
        shape: RoundedPolygonBorder(
          polygon: estaLleno ? MaterialShapes.clover4 : MaterialShapes.circle,
        ),
      ),
    );
  }
}

class _TeclaNumericaM3 extends StatefulWidget {
  final TemaApp tema;
  final String digito;
  final Function(String) alPresionar;
  final double escala;

  const _TeclaNumericaM3({
    required this.tema,
    required this.digito,
    required this.alPresionar,
    required this.escala,
  });

  @override
  State<_TeclaNumericaM3> createState() => _TeclaNumericaM3State();
}

class _TeclaNumericaM3State extends State<_TeclaNumericaM3> {
  bool _presionada = false;
  bool _longPresionada = false;

  @override
  Widget build(BuildContext context) {
    final colorFondo = (_presionada || _longPresionada)
        ? widget.tema.buttonPressed
        : widget.tema.buttonDefault;
    final colorTexto = (_presionada || _longPresionada)
        ? widget.tema.buttonTextPressed
        : widget.tema.buttonText;

    return GestureDetector(
      onTapDown: (_) => setState(() => _presionada = true),
      onTapUp: (_) {
        widget.alPresionar(widget.digito);
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _presionada = false);
        });
      },
      onTapCancel: () => setState(() => _presionada = false),
      onLongPressStart: (_) => setState(() => _longPresionada = true),
      onLongPressEnd: (_) {
        widget.alPresionar(widget.digito);
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _longPresionada = false);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: const ElasticOutCurve(0.85),
        width: 95 * widget.escala,
        height: 95 * widget.escala,
        margin: EdgeInsets.all(4 * widget.escala),
        decoration: ShapeDecoration(
          color: colorFondo,
          shape: RoundedPolygonBorder(
            polygon: _longPresionada
                ? MaterialShapes.gem
                : MaterialShapes.cookie6,
          ),
        ),
        child: Center(
          child: Text(
            widget.digito,
            style: GoogleFonts.bangers(
              fontSize: 42 * widget.escala,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
        ),
      ),
    );
  }
}

class _TeclaBorrarM3 extends StatefulWidget {
  final TemaApp tema;
  final VoidCallback alPresionar;
  final double escala;

  const _TeclaBorrarM3({
    required this.tema,
    required this.alPresionar,
    required this.escala,
  });

  @override
  State<_TeclaBorrarM3> createState() => _TeclaBorrarM3State();
}

class _TeclaBorrarM3State extends State<_TeclaBorrarM3> {
  bool _presionada = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _presionada = true),
      onTapUp: (_) {
        widget.alPresionar();
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _presionada = false);
        });
      },
      onTapCancel: () => setState(() => _presionada = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 95 * widget.escala,
        height: 95 * widget.escala,
        margin: EdgeInsets.all(4 * widget.escala),
        decoration: ShapeDecoration(
          color: _presionada ? widget.tema.accent : Colors.transparent,
          shape: RoundedPolygonBorder(polygon: MaterialShapes.slanted),
        ),
        child: Icon(
          Icons.backspace_outlined,
          size: 32 * widget.escala,
          color: _presionada ? widget.tema.onAccent : widget.tema.accent,
        ),
      ),
    );
  }
}
