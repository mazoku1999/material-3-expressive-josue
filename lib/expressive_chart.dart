import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

void main() => runApp(const M3EApp());

class M3EApp extends StatelessWidget {
  const M3EApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4),
        textTheme: GoogleFonts.robotoFlexTextTheme(),
      ),
      home: const HealthDashboard(),
    );
  }
}

class HealthDashboard extends StatelessWidget {
  const HealthDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> weeklyData = [
      {'day': 'M', 'value': 5200, 'goal': false},
      {'day': 'T', 'value': 8100, 'goal': false},
      {'day': 'W', 'value': 10500, 'goal': true},
      {'day': 'T', 'value': 3200, 'goal': false},
      {'day': 'F', 'value': 14800, 'goal': true},
      {'day': 'S', 'value': 7200, 'goal': false},
      {'day': 'S', 'value': 11200, 'goal': true},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF),
      appBar: AppBar(title: const Text("Steps Dashboard"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: M3EProfessionalChart(
          data: weeklyData,
          // Puedes ajustar esta altura a 650 o cualquier valor y no dará error
          maxHeight: 400,
          maxValue: 15000,
          goalValue: 10000,
          internalPadding: 3.0,
          minBarWidth: 5,
        ),
      ),
    );
  }
}

class M3EProfessionalChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final double? maxHeight;
  final double maxValue;
  final double goalValue;
  final double internalPadding;
  final double minBarWidth;

  const M3EProfessionalChart({
    super.key,
    required this.data,
    this.maxHeight,
    required this.maxValue,
    required this.goalValue,
    this.internalPadding = 4.0,
    this.minBarWidth = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    const double yAxisWidth = 45.0;
    const double xAxisHeight = 45.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double finalHeight = maxHeight ?? constraints.maxHeight;
        final double availableWidth = constraints.maxWidth - yAxisWidth;
        final double totalRequiredWidth =
            data.length * (minBarWidth + (internalPadding * 2));
        final bool shouldScroll = totalRequiredWidth > availableWidth;

        return SizedBox(
          height: finalHeight,
          child: Stack(
            children: [
              _ChartGrid(
                height: finalHeight - xAxisHeight,
                maxValue: maxValue,
                goalValue: goalValue,
                labelWidth: yAxisWidth,
              ),
              Positioned.fill(
                right: yAxisWidth,
                child: shouldScroll
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: data
                              .map(
                                (item) => SizedBox(
                                  width: minBarWidth + (internalPadding * 2),
                                  child: _buildBar(
                                    item,
                                    finalHeight - xAxisHeight,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      )
                    : Row(
                        children: data
                            .map(
                              (item) => Expanded(
                                child: _buildBar(
                                  item,
                                  finalHeight - xAxisHeight,
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBar(Map<String, dynamic> item, double contentHeight) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: internalPadding),
      child: _M3EBar(
        label: item['day'],
        value: item['value'],
        isGoal: item['goal'],
        maxContentHeight: contentHeight,
        maxValue: maxValue,
      ),
    );
  }
}

class _M3EBar extends StatefulWidget {
  final String label;
  final int value;
  final bool isGoal;
  final double maxContentHeight;
  final double maxValue;

  const _M3EBar({
    required this.label,
    required this.value,
    required this.isGoal,
    required this.maxContentHeight,
    required this.maxValue,
  });

  @override
  State<_M3EBar> createState() => _M3EBarState();
}

class _M3EBarState extends State<_M3EBar> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    // AJUSTE PARA EL OVERFLOW:
    // Curves.elasticOut puede rebotar hasta un 15-20% extra.
    // Reservamos espacio para labels (40) y un margen de rebote (0.85).
    final double reservedForText = 55.0;
    final double overshootMargin = 0.85;
    final double targetHeight =
        (widget.value / widget.maxValue) *
        (widget.maxContentHeight - reservedForText) *
        overshootMargin;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double barWidth = constraints.maxWidth;
        // El icono se ajusta proporcionalmente al ancho
        final double flowerSize = math.min(barWidth * 0.75, 42.0);

        return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedScale(
                scale: _isPressed ? 0.94 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: targetHeight),
                      duration: const Duration(milliseconds: 1400),
                      curve: Curves.elasticOut,
                      builder: (context, val, child) {
                        return Container(
                          width: double.infinity,
                          height: val,
                          decoration: BoxDecoration(
                            color: widget.isGoal
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF6750A4),
                            borderRadius: BorderRadius.circular(barWidth / 2),
                          ),
                        );
                      },
                    ),
                    // Solo mostramos la flor si la barra ha crecido lo suficiente
                    if (widget.isGoal)
                      Positioned(
                        top: 6,
                        child: _AchievementFlower(size: flowerSize),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.label,
                textScaler: const TextScaler.linear(1.0),
                style: GoogleFonts.robotoFlex(
                  fontWeight: widget.label == 'S'
                      ? FontWeight.w900
                      : FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }
}

class _AchievementFlower extends StatelessWidget {
  final double size;
  const _AchievementFlower({required this.size});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack),
      builder: (context, scale, child) {
        // Transform.scale asegura que el icono (o SVG) se ajuste al tamaño calculado
        return Transform.scale(
          scale: scale,
          child: CustomPaint(
            size: Size(size, size),
            painter: FlowerPainter(),
            child: SizedBox(
              width: size,
              height: size,
              // El icono interno también se escala proporcionalmente
              child: Icon(Icons.check, size: size * 0.5, color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}

class _ChartGrid extends StatelessWidget {
  final double height;
  final double maxValue;
  final double goalValue;
  final double labelWidth;

  const _ChartGrid({
    required this.height,
    required this.maxValue,
    required this.goalValue,
    required this.labelWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _gridLine("${(maxValue / 1000).toInt()}k", false),
        const Spacer(),
        _gridLine("${(goalValue / 1000).toInt()}k", true),
        const Spacer(),
        _gridLine("${(maxValue / 3000).toInt()}k", false),
        const Spacer(),
        _gridLine("0k", false),
        const SizedBox(height: 45),
      ],
    );
  }

  Widget _gridLine(String label, bool isGoal) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: isGoal ? 2 : 1,
            color: isGoal ? Colors.purple.withOpacity(0.3) : Colors.black12,
          ),
        ),
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}

class FlowerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF81C784)
      ..style = PaintingStyle.fill;
    final path = Path();
    const petals = 12;
    final radius = size.width / 2;
    final innerRadius = radius * 0.85;

    for (int i = 0; i < petals * 2; i++) {
      double angle = (i * math.pi) / petals;
      double r = i.isEven ? radius : innerRadius;
      double x = radius + r * math.cos(angle);
      double y = radius + r * math.sin(angle);
      if (i == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
