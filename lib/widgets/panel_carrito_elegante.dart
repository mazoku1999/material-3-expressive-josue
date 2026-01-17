import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wave_divider/wave_divider.dart';
import 'package:m3_expressive_shapes/m3_expressive_shapes.dart';
import 'dart:math' as math;
import '../pantallas/pantalla_pos_venta.dart';

/// Panel lateral elegante para el carrito de compras
/// Diseño Material 3 - Estilo azul/blanco elegante
class PanelCarritoElegante extends StatefulWidget {
  final List<ItemCarrito> carrito;
  final double total;
  final VoidCallback? alPagar;
  final VoidCallback? alLimpiar;
  final VoidCallback? alVerComandas;
  final VoidCallback? alCerrarSesion;
  final Function(Producto, bool)? alModificarCantidad;

  const PanelCarritoElegante({
    super.key,
    required this.carrito,
    required this.total,
    this.alPagar,
    this.alLimpiar,
    this.alVerComandas,
    this.alCerrarSesion,
    this.alModificarCantidad,
  });

  @override
  State<PanelCarritoElegante> createState() => _PanelCarritoEleganteState();
}

class _PanelCarritoEleganteState extends State<PanelCarritoElegante>
    with SingleTickerProviderStateMixin {
  late AnimationController _controladorRotacion;

  // Colores del diseño
  static const Color _colorPrimario = Color(0xFF1E40AF);
  static const Color _colorPrimarioClaro = Color(0xFF3B82F6);
  static const Color _colorTexto = Color(0xFF1F2937);
  static const Color _colorTextoSecundario = Color(0xFF6B7280);
  static const Color _colorFondo = Colors.white;
  static const Color _colorBorde = Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    _controladorRotacion = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controladorRotacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final panelWidth = size.width > 1200
        ? size.width * 0.22
        : size.width > 800
        ? size.width * 0.26
        : size.width * 0.30;
    final padding = size.width > 1200
        ? 16.0
        : size.width > 800
        ? 14.0
        : 10.0;

    return SafeArea(
      child: Container(
        width: panelWidth,
        margin: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: _colorFondo,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(-4, 0),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              _construirBotonesAccion(screenHeight),
              SizedBox(height: screenHeight * 0.015),
              _construirDivisorWavy(),
              SizedBox(height: screenHeight * 0.01),
              _construirTituloOrden(screenHeight),
              SizedBox(height: screenHeight * 0.01),
              Expanded(child: _construirListaOrdenes(screenHeight)),
              SizedBox(height: screenHeight * 0.01),
              _construirDivisorWavy(),
              SizedBox(height: screenHeight * 0.015),
              _construirTarjetaTotal(screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirBotonesAccion(double screenHeight) {
    final iconSize = screenHeight > 800 ? 20.0 : 16.0;
    final fontSize = screenHeight > 800 ? 11.0 : 9.0;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: widget.alVerComandas,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: _colorPrimario.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: iconSize,
                    color: _colorPrimario,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Comandas',
                    style: GoogleFonts.poppins(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: _colorPrimario,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: widget.alCerrarSesion,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.logout_rounded,
              size: iconSize,
              color: Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirTituloOrden(double screenHeight) {
    final titleFontSize = screenHeight > 800 ? 18.0 : 15.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Mi Orden',
          style: GoogleFonts.poppins(
            fontSize: titleFontSize,
            fontWeight: FontWeight.w800,
            color: _colorTexto,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _colorPrimario.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${widget.carrito.length}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _colorPrimario,
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirDivisorWavy() {
    return WaveDivider(
      thickness: 2,
      color: _colorPrimario.withOpacity(0.5),
      waveHeight: 3,
      waveWidth: 10,
    );
  }

  Widget _construirListaOrdenes(double screenHeight) {
    if (widget.carrito.isEmpty) {
      return _construirCarritoVacio(screenHeight);
    }

    return ListView.separated(
      itemCount: widget.carrito.length,
      separatorBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: _DivisorPunteado(),
      ),
      itemBuilder: (_, index) =>
          _construirItemOrden(widget.carrito[index], screenHeight),
    );
  }

  Widget _construirCarritoVacio(double screenHeight) {
    final iconSize = screenHeight > 800 ? 28.0 : 22.0;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: iconSize,
            color: _colorPrimario.withOpacity(0.3),
          ),
          const SizedBox(height: 6),
          Text(
            'Carrito vacío',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _colorTextoSecundario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirItemOrden(ItemCarrito item, double screenHeight) {
    final imageSize = screenHeight > 800 ? 44.0 : 36.0;
    final fontSize = screenHeight > 800 ? 12.0 : 10.0;
    final iconSize = screenHeight > 800 ? 18.0 : 14.0;

    return Row(
      children: [
        Container(
          width: imageSize,
          height: imageSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFF8FAFC),
          ),
          child: item.producto.imagenUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.producto.imagenUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.local_drink_rounded,
                      size: iconSize,
                      color: _colorPrimario,
                    ),
                  ),
                )
              : Icon(
                  item.producto.icono,
                  size: iconSize,
                  color: _colorPrimario,
                ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.producto.nombre,
                style: GoogleFonts.poppins(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: _colorTexto,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${item.producto.precio.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: _colorPrimario,
                    ),
                  ),
                  _construirControlCantidad(item, fontSize - 2),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirControlCantidad(ItemCarrito item, double fontSize) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _colorBorde),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _botonCantidad(
            Icons.remove_rounded,
            () => widget.alModificarCantidad?.call(item.producto, false),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _colorPrimario,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${item.cantidad}',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          _botonCantidad(
            Icons.add_rounded,
            () => widget.alModificarCantidad?.call(item.producto, true),
          ),
        ],
      ),
    );
  }

  Widget _botonCantidad(IconData icono, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icono,
          size: 12,
          color: icono == Icons.add_rounded
              ? _colorPrimario
              : _colorTextoSecundario,
        ),
      ),
    );
  }

  Widget _construirTarjetaTotal(double screenHeight) {
    final padding = screenHeight > 800 ? 14.0 : 10.0;
    final fontSize = screenHeight > 800 ? 12.0 : 10.0;
    final shapeSize = screenHeight > 800 ? 32.0 : 26.0;
    final hayProductos = widget.carrito.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_colorPrimario, _colorPrimarioClaro],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: _colorPrimario.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              Text(
                '\$${widget.total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: fontSize + 4,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.01),
          GestureDetector(
            onTap: hayProductos ? widget.alPagar : null,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: padding * 0.6),
              decoration: BoxDecoration(
                color: hayProductos
                    ? Colors.white
                    : Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hayProductos)
                    SizedBox(
                      width: shapeSize,
                      height: shapeSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _controladorRotacion,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _controladorRotacion.value * 2 * math.pi,
                                child: Container(
                                  width: shapeSize,
                                  height: shapeSize,
                                  decoration: ShapeDecoration(
                                    color: _colorPrimario,
                                    shape: RoundedPolygonBorder(
                                      polygon: MaterialShapes.verySunny,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          Icon(
                            Icons.payment_rounded,
                            color: Colors.white,
                            size: shapeSize * 0.5,
                          ),
                        ],
                      ),
                    )
                  else
                    Icon(
                      Icons.payment_rounded,
                      color: _colorPrimario.withOpacity(0.5),
                      size: shapeSize * 0.6,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    'Pagar',
                    style: GoogleFonts.poppins(
                      color: hayProductos
                          ? _colorPrimario
                          : _colorPrimario.withOpacity(0.5),
                      fontWeight: FontWeight.w700,
                      fontSize: fontSize,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Divisor punteado personalizado
class _DivisorPunteado extends StatelessWidget {
  const _DivisorPunteado();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashCount = (constraints.constrainWidth() / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            dashCount,
            (_) => Container(
              width: 4,
              height: 1,
              color: const Color(0xFF1E40AF).withOpacity(0.25),
            ),
          ),
        );
      },
    );
  }
}
