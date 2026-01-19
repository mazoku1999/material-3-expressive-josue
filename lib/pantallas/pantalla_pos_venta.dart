import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_m3shapes/flutter_m3shapes.dart';
import 'package:m3_expressive_shapes/m3_expressive_shapes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:m3_expressive_shapes/shapes/_shapes.dart';
import '../tema/tema_app.dart';
import '../expressive_button_group.dart';
import '../widgets/panel_carrito_elegante.dart';
// import '../shapes/formas_shapes.dart'; // Importado para FormasShapes.slanted()
import 'dart:math';

/// Modelo de producto para el POS
class Producto {
  final String id;
  final String nombre;
  final double precio;
  final String categoria;
  final IconData icono;
  final Color? colorFondo;
  final int stock;
  final String? imagenUrl;

  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    this.icono = Icons.local_drink_rounded,
    this.colorFondo,
    this.stock = 50,
    this.imagenUrl,
  });
}

/// Item en el carrito
class ItemCarrito {
  final Producto producto;
  int cantidad;

  ItemCarrito({required this.producto, this.cantidad = 1});

  double get subtotal => producto.precio * cantidad;
}

/// Pantalla principal del POS de venta
class PantallaPosVenta extends StatefulWidget {
  final String nombreEvento;
  final String nombreBarra;
  final String nombreOperador;
  final String rolOperador;
  final List<Producto>? productos;

  const PantallaPosVenta({
    super.key,
    this.nombreEvento = 'CASA DEL PERREO',
    this.nombreBarra = 'VIP Zone',
    this.nombreOperador = 'Juan Pérez',
    this.rolOperador = 'Mesero',
    this.productos,
  });

  @override
  State<PantallaPosVenta> createState() => _PantallaPosVentaState();
}

class _PantallaPosVentaState extends State<PantallaPosVenta>
    with TickerProviderStateMixin {
  late List<Producto> _productos;
  final List<ItemCarrito> _carrito = [];
  int _indiceCategoriaSeleccionada = 0;
  bool _procesandoPago = false;
  bool _pagoExitoso = false;

  late AnimationController _controladorPago;
  late Animation<double> _animacionPago;

  // Colores para las tarjetas de productos
  static final List<Color> _coloresFondo = [
    const Color(0xFFFFF9C4),
    const Color(0xFFE8F5E9),
    const Color(0xFFFFE4C9),
    const Color(0xFFE3F2FD),
    const Color(0xFFFCE4EC),
    const Color(0xFFE1BEE7),
    const Color(0xFFB2EBF2),
    const Color(0xFFFFCCBC),
  ];

  @override
  void initState() {
    super.initState();
    _productos = widget.productos ?? _productosDemo();

    _controladorPago = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animacionPago = CurvedAnimation(
      parent: _controladorPago,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controladorPago.dispose();
    super.dispose();
  }

  List<Producto> _productosDemo() {
    return [
      Producto(
        id: '1',
        nombre: 'Paceña',
        precio: 35.0,
        categoria: 'Cervezas',
        icono: Icons.sports_bar_rounded,
        colorFondo: const Color(0xFFFFF9C4),
        stock: 120,
        imagenUrl:
            'https://cashlatinoabad.com/Media/cashlatinoabad/Cervezas/paCE%C3%91A_LATA.png',
      ),
      Producto(
        id: '2',
        nombre: 'Fernet',
        precio: 80.0,
        categoria: 'Licores',
        icono: Icons.local_bar_rounded,
        colorFondo: const Color(0xFFE8F5E9),
        stock: 25,
        imagenUrl:
            'https://curiada.com/cdn/shop/products/FernetTransp.png?v=1628101437&width=1000',
      ),
      Producto(
        id: '3',
        nombre: 'Whisky Premium',
        precio: 150.0,
        categoria: 'Licores',
        icono: Icons.liquor_rounded,
        colorFondo: const Color(0xFFFFE4C9),
        stock: 15,
        imagenUrl: 'https://pngimg.com/d/whisky_PNG21.png',
      ),
      Producto(
        id: '4',
        nombre: 'Johnnie Walker Blue',
        precio: 350.0,
        categoria: 'Premium',
        icono: Icons.wine_bar_rounded,
        colorFondo: const Color(0xFFE3F2FD),
        stock: 8,
        imagenUrl:
            'https://vintagemattituck.com/cdn/shop/products/01-johnnie-walker-blue-label_1024x1024.png?v=1507681834',
      ),
      Producto(
        id: '5',
        nombre: 'Vino Tinto',
        precio: 120.0,
        categoria: 'Vinos',
        icono: Icons.wine_bar_rounded,
        colorFondo: const Color(0xFFFCE4EC),
        stock: 30,
        imagenUrl:
            'https://www.boutiqueduvin.com/web/image/product.template/10279/image_1024?unique=261762b',
      ),
      Producto(
        id: '6',
        nombre: 'Gin Tonic',
        precio: 55.0,
        categoria: 'Cócteles',
        icono: Icons.local_cafe_rounded,
        colorFondo: const Color(0xFFE1BEE7),
        stock: 45,
      ),
      Producto(
        id: '7',
        nombre: 'Mojito',
        precio: 50.0,
        categoria: 'Cócteles',
        icono: Icons.emoji_food_beverage_rounded,
        colorFondo: const Color(0xFFB2EBF2),
        stock: 60,
      ),
      Producto(
        id: '8',
        nombre: 'Margarita',
        precio: 60.0,
        categoria: 'Cócteles',
        icono: Icons.nightlife_rounded,
        colorFondo: const Color(0xFFFFCCBC),
        stock: 35,
      ),
      Producto(
        id: '9',
        nombre: 'Cuba Libre',
        precio: 45.0,
        categoria: 'Cócteles',
        icono: Icons.coffee_rounded,
        colorFondo: const Color(0xFFFFF9C4),
        stock: 50,
      ),
      Producto(
        id: '10',
        nombre: 'Agua Mineral',
        precio: 15.0,
        categoria: 'Sin Alcohol',
        icono: Icons.water_drop_rounded,
        colorFondo: const Color(0xFFE3F2FD),
        stock: 200,
      ),
    ];
  }

  List<String> get _categorias {
    final cats = _productos.map((p) => p.categoria).toSet().toList();
    return ['Todos', ...cats];
  }

  List<Producto> get _productosFiltrados {
    final categoriaSeleccionada = _categorias[_indiceCategoriaSeleccionada];
    if (categoriaSeleccionada == 'Todos') return _productos;
    return _productos
        .where((p) => p.categoria == categoriaSeleccionada)
        .toList();
  }

  double get _total => _carrito.fold(0, (sum, item) => sum + item.subtotal);
  int get _totalItems => _carrito.fold(0, (sum, item) => sum + item.cantidad);

  void _agregarAlCarrito(Producto producto) {
    HapticFeedback.lightImpact();
    setState(() {
      final existente = _carrito.where(
        (item) => item.producto.id == producto.id,
      );
      if (existente.isNotEmpty) {
        existente.first.cantidad++;
      } else {
        _carrito.add(ItemCarrito(producto: producto));
      }
    });
  }

  void _quitarDelCarrito(Producto producto) {
    HapticFeedback.selectionClick();
    setState(() {
      final existente = _carrito.where(
        (item) => item.producto.id == producto.id,
      );
      if (existente.isNotEmpty) {
        if (existente.first.cantidad > 1) {
          existente.first.cantidad--;
        } else {
          _carrito.removeWhere((item) => item.producto.id == producto.id);
        }
      }
    });
  }

  void _limpiarCarrito() {
    HapticFeedback.mediumImpact();
    setState(() {
      _carrito.clear();
    });
  }

  Future<void> _procesarPago() async {
    if (_carrito.isEmpty) return;

    HapticFeedback.heavyImpact();
    setState(() => _procesandoPago = true);

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _procesandoPago = false;
      _pagoExitoso = true;
    });

    _controladorPago.forward();

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _pagoExitoso = false;
      _carrito.clear();
    });
    _controladorPago.reset();
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.tema;
    final esMovil = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: tema.panelIzquierdo,
      body: SafeArea(
        child: Stack(
          children: [
            esMovil
                ? _construirLayoutMovil(tema)
                : _construirLayoutEscritorio(tema),
            if (_procesandoPago) _construirOverlayProcesando(tema),
            if (_pagoExitoso) _construirOverlayExito(tema),
          ],
        ),
      ),
    );
  }

  Widget _construirLayoutMovil(TemaApp tema) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: _construirEncabezado(tema),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _construirCategorias(tema),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _construirGridProductos(tema),
          ),
        ),
        if (_carrito.isNotEmpty) _construirBarraCarritoMovil(tema),
      ],
    );
  }

  Widget _construirLayoutEscritorio(TemaApp tema) {
    return Row(
      children: [
        // Panel izquierdo - Productos
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _construirEncabezado(tema),
                const SizedBox(height: 24),
                _construirCategorias(tema),
                const SizedBox(height: 24),
                Expanded(child: _construirGridProductos(tema)),
              ],
            ),
          ),
        ),
        PanelCarritoElegante(
          carrito: _carrito,
          total: _total,
          alLimpiar: _limpiarCarrito,
          alPagar: _procesarPago,
          alVerComandas: () {}, // TODO: Implementar
          alCerrarSesion: () => Navigator.pop(context),
          alModificarCantidad: (producto, esAgregar) {
            if (esAgregar) {
              _agregarAlCarrito(producto);
            } else {
              _quitarDelCarrito(producto);
            }
          },
        ),
      ],
    );
  }

  Widget _construirEncabezado(TemaApp tema) {
    final colorTexto = tema.onPanelIzquierdo;

    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 52,
            height: 52,
            decoration: ShapeDecoration(
              color: tema.surfaceContainerHigh,
              shape: RoundedPolygonBorder(polygon: MaterialShapes.gem),
            ),
            child: Icon(Icons.arrow_back_rounded, color: colorTexto, size: 24),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selecciona tus',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  color: colorTexto.withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Productos',
                style: GoogleFonts.bangers(
                  fontSize: 36,
                  color: colorTexto,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        Text(
          '🍹 Barra ${widget.nombreBarra}',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colorTexto,
          ),
        ),
      ],
    );
  }

  Widget _construirCategorias(TemaApp tema) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categorias.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final categoria = _categorias[index];
          final isSelected = index == _indiceCategoriaSeleccionada;
          return _ItemCategoria(
            label: categoria,
            isSelected: isSelected,
            tema: tema,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _indiceCategoriaSeleccionada = index);
            },
          );
        },
      ),
    );
  }

  Widget _construirGridProductos(TemaApp tema) {
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _productosFiltrados.length,
      itemBuilder: (context, index) {
        final producto = _productosFiltrados[index];
        final cantidadEnCarrito = _carrito
            .where((item) => item.producto.id == producto.id)
            .fold(0, (sum, item) => sum + item.cantidad);

        return _TarjetaProducto(
          tema: tema,
          producto: producto,
          cantidadEnCarrito: cantidadEnCarrito,
          alAgregar: _agregarAlCarrito,
          indice: index,
          coloresPastel: _coloresFondo,
        );
      },
    );
  }

  Widget _construirBarraCarritoMovil(TemaApp tema) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$_totalItems items',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      color: TemaApp.colorTextoParaFondo(
                        tema.surface,
                      ).withOpacity(0.6),
                    ),
                  ),
                  Text(
                    '\$ ${_total.toStringAsFixed(2)}',
                    style: GoogleFonts.bangers(
                      fontSize: 24,
                      color: TemaApp.colorTextoParaFondo(tema.surface),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _procesarPago,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: tema.secondary,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  children: [
                    Text(
                      'Pagar',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: tema.onSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.shopping_cart_checkout_rounded,
                      size: 20,
                      color: tema.onSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirOverlayProcesando(TemaApp tema) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(48),
          decoration: BoxDecoration(
            color: tema.surface,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  color: tema.primary,
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Procesando...',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: TemaApp.colorTextoParaFondo(tema.surface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirOverlayExito(TemaApp tema) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: ScaleTransition(
          scale: _animacionPago,
          child: Container(
            padding: const EdgeInsets.all(48),
            decoration: BoxDecoration(
              color: tema.surface,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 48,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  '¡Pago exitoso!',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: TemaApp.colorTextoParaFondo(tema.surface),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Gracias por tu compra',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    color: TemaApp.colorTextoParaFondo(
                      tema.surface,
                    ).withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemCategoria extends StatelessWidget {
  final String label;
  final bool isSelected;
  final TemaApp tema;
  final VoidCallback onTap;

  const _ItemCategoria({
    super.key,
    required this.label,
    required this.isSelected,
    required this.tema,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _CategoryCustomPainter(
          isSelected: isSelected,
          color: isSelected ? tema.secondary : tema.outline.withOpacity(0.3),
          shadowColor: tema.secondary.withOpacity(0.4),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
          child: Center(
            child: Text(
              label,
              style: isSelected
                  ? GoogleFonts.bangers(
                      fontSize: 16,
                      color: tema.onSecondary,
                      letterSpacing: 1.0,
                    )
                  : GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: tema.onPanelIzquierdo.withOpacity(0.7),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCustomPainter extends CustomPainter {
  final bool isSelected;
  final Color color;
  final Color shadowColor;

  _CategoryCustomPainter({
    required this.isSelected,
    required this.color,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = isSelected ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = isSelected ? 0 : 1.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double slant = 10.0;
    final double radius = 8.0;

    // Custom Slanted Shape with rounded corners
    // Top-Left
    path.moveTo(slant + radius, 0);
    // Top-Right
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width - (slant * 0.2), radius);
    // Bottom-Right
    path.lineTo(size.width - slant, size.height - radius);
    path.quadraticBezierTo(
        size.width - slant, size.height, size.width - slant - radius, size.height);
    // Bottom-Left
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, slant * 0.2, size.height - radius);
    // Top-Left Close
    path.lineTo(slant, radius);
    path.quadraticBezierTo(slant, 0, slant + radius, 0);

    path.close();

    if (isSelected) {
      canvas.drawShadow(path, shadowColor, 4, true);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CategoryCustomPainter oldDelegate) {
    return oldDelegate.isSelected != isSelected ||
        oldDelegate.color != color;
  }
}

/// Tarjeta de producto rediseñada con anillo de stock estilo Duolingo
class _TarjetaProducto extends StatefulWidget {
  final TemaApp tema;
  final Producto producto;
  final int cantidadEnCarrito;
  final Function(Producto) alAgregar;
  final int indice;
  final List<Color> coloresPastel;

  const _TarjetaProducto({
    required this.tema,
    required this.producto,
    required this.cantidadEnCarrito,
    required this.alAgregar,
    required this.indice,
    required this.coloresPastel,
  });

  @override
  State<_TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<_TarjetaProducto> {
  bool _presionada = false;

  @override
  Widget build(BuildContext context) {
    final cantidadEnCarrito = widget.cantidadEnCarrito;
    final stockDisponible = widget.producto.stock - cantidadEnCarrito;
    final agotado = stockDisponible <= 0;
    final porcentajeStock = widget.producto.stock > 0
        ? stockDisponible / widget.producto.stock
        : 0.0;

    final colorTexto = widget.tema.onSurface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final anchoDisponible = constraints.maxWidth;

        final fontSizeNombre = (anchoDisponible * 0.09).clamp(11.0, 14.0);
        final fontSizePrecio = (anchoDisponible * 0.11).clamp(14.0, 20.0);
        final fontSizeBadge = (anchoDisponible * 0.08).clamp(10.0, 14.0);

        return GestureDetector(
          onTapDown: (_) => setState(() => _presionada = true),
          onTapUp: (_) => setState(() => _presionada = false),
          onTapCancel: () => setState(() => _presionada = false),
          onTap: agotado ? null : () => widget.alAgregar(widget.producto),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            transform: Matrix4.identity()..scale(_presionada ? 0.95 : 1.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Anillo de stock con imagen
                      Expanded(
                        flex: 3,
                        child: Center(
                          child: LayoutBuilder(
                            builder: (context, innerConstraints) {
                              final tamanoAnillo =
                                  innerConstraints.maxWidth * 0.85;
                              final tamanoFuego = (tamanoAnillo * 0.12).clamp(
                                12.0,
                                16.0,
                              );
                              final fontSizeBadgeStock = (tamanoAnillo * 0.11)
                                  .clamp(11.0, 14.0);

                              Color colorBadge;
                              if (agotado) {
                                colorBadge = Colors.grey.shade600;
                              } else if (stockDisponible <= 3) {
                                colorBadge = const Color(0xFFFF4B4B); // Rojo
                              } else if (stockDisponible <= 10) {
                                colorBadge = Colors.orange;
                              } else {
                                colorBadge = widget.tema.secondary;
                              }

                              return SizedBox(
                                width: tamanoAnillo,
                                height: tamanoAnillo + 5,
                                child: Stack(
                                  alignment: Alignment.topCenter,
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Anillo de stock
                                    CustomPaint(
                                      size: Size(tamanoAnillo, tamanoAnillo),
                                      painter: _AnilloStockPainter(
                                        porcentaje: porcentajeStock,
                                        stockInicial: widget.producto.stock,
                                        stockActual: stockDisponible,
                                        colorPrimario: widget.tema.secondary,
                                        colorSecundario: widget.tema.primary,
                                        strokeWidth: (tamanoAnillo * 0.09)
                                            .clamp(10.0, 18.0),
                                      ),
                                      child: Container(
                                        width: tamanoAnillo,
                                        height: tamanoAnillo,
                                        padding: EdgeInsets.all(
                                          tamanoAnillo * 0.12,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                widget.tema.secondaryContainer,
                                          ),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              // Imagen o icono del producto
                                              widget.producto.imagenUrl != null
                                                  ? ClipOval(
                                                      child: Image.network(
                                                        widget
                                                            .producto
                                                            .imagenUrl!,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (
                                                              _,
                                                              __,
                                                              ___,
                                                            ) => Icon(
                                                              Icons
                                                                  .local_bar_rounded,
                                                              size:
                                                                  tamanoAnillo *
                                                                  0.35,
                                                              color: widget
                                                                  .tema
                                                                  .onSecondaryContainer,
                                                            ),
                                                      ),
                                                    )
                                                  : Center(
                                                      child: Icon(
                                                        Icons.local_bar_rounded,
                                                        size:
                                                            tamanoAnillo * 0.35,
                                                        color: widget
                                                            .tema
                                                            .onSecondaryContainer,
                                                      ),
                                                    ),
                                              // Overlay de agotado
                                              if (agotado)
                                                Container(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.black
                                                        .withOpacity(0.6),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      'AGOTADO',
                                                      style:
                                                          GoogleFonts.bangers(
                                                            fontSize:
                                                                tamanoAnillo *
                                                                0.16,
                                                            color: Colors.white,
                                                            letterSpacing: 1,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Badge de stock
                                    Positioned(
                                      bottom: 8,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: tamanoAnillo * 0.09,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorBadge,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons
                                                  .local_fire_department_rounded,
                                              color: Colors.white,
                                              size: tamanoFuego,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              agotado
                                                  ? '0'
                                                  : '$stockDisponible',
                                              style: GoogleFonts.spaceGrotesk(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w900,
                                                fontSize: fontSizeBadgeStock,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      Expanded(
                        flex: 1,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Nombre del producto
                              SizedBox(
                                width: anchoDisponible * 0.9,
                                child: Text(
                                  widget.producto.nombre,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: fontSizeNombre,
                                    fontWeight: FontWeight.w700,
                                    color: colorTexto,
                                  ),
                                ),
                              ),

                              // Precio
                              Text(
                                '\$ ${widget.producto.precio.toStringAsFixed(0)}',
                                style: GoogleFonts.bangers(
                                  fontSize: fontSizePrecio,
                                  color: widget.tema.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Badge de cantidad agregada
                if (widget.cantidadEnCarrito > 0)
                  Positioned(
                    top: -8,
                    right: -8,
                    child: Container(
                      width: anchoDisponible * 0.22,
                      height: anchoDisponible * 0.22,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                        maxWidth: 38,
                        maxHeight: 38,
                      ),
                      decoration: ShapeDecoration(
                        color: widget.tema.primary,
                        shape: RoundedPolygonBorder(
                          polygon: MaterialShapes.slanted,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${widget.cantidadEnCarrito}',
                          style: GoogleFonts.bangers(
                            fontSize: fontSizeBadge + 4,
                            color: widget.tema.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AnilloStockPainter extends CustomPainter {
  final double porcentaje;
  final int stockInicial;
  final int stockActual;
  final Color colorPrimario;
  final Color colorSecundario;
  final double strokeWidth;

  final int totalSegmentos = 7;

  _AnilloStockPainter({
    required this.porcentaje,
    required this.stockInicial,
    required this.stockActual,
    required this.colorPrimario,
    required this.colorSecundario,
    this.strokeWidth = 10.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Calcular cuantos segmentos estan "llenos"
    final segmentosLlenos = (porcentaje * totalSegmentos).ceil();

    const double totalSweepAngle = 4.6;
    final double capAngle = (strokeWidth / 2) / radius;
    const double visualGap = 0.08;
    final double distanceBetweenCenters = visualGap + (capAngle * 2);
    final double segmentStep = totalSweepAngle / totalSegmentos;
    final double actualSweep = segmentStep - distanceBetweenCenters;
    final double startOrigin =
        (3.14159 / 2) + ((2 * 3.14159 - totalSweepAngle) / 2);

    for (int i = 0; i < totalSegmentos; i++) {
      // Determinar color del segmento
      if (i < segmentosLlenos) {
        // Segmento lleno - verde si hay buen stock, naranja/rojo si bajo
        if (stockActual <= 3) {
          paint.color = const Color(0xFFFF4B4B); // Rojo
        } else if (stockActual <= 10) {
          paint.color = const Color(0xFFFFC800); // Amarillo
        } else {
          paint.color = const Color(0xFF58CC02); // Verde
        }
      } else {
        // Segmento vacio
        paint.color = const Color(0xFFE5E5E5);
      }

      final double startAngle =
          startOrigin + (segmentStep * i) + (distanceBetweenCenters / 2);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        actualSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnilloStockPainter oldDelegate) {
    return oldDelegate.porcentaje != porcentaje ||
        oldDelegate.stockActual != stockActual;
  }
}
