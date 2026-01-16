import 'package:button_group_m3e/button_group_m3e.dart';
import 'package:button_m3e/button_m3e.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';

import 'package:icon_button_m3e/icon_button_m3e.dart';
import 'package:slider_m3e/slider_m3e.dart';

void main() => runApp(const Material3ExpressiveApp());

class Material3ExpressiveApp extends StatelessWidget {
  const Material3ExpressiveApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4),
        brightness: Brightness.light,
      ),
      home: const SeniorExpressiveScaffold(),
    );
  }
}

/// --- SCAFFOLD DE DEMOSTRACIÓN (Layout Safe) ---
class SeniorExpressiveScaffold extends StatefulWidget {
  const SeniorExpressiveScaffold({super.key});
  @override
  State<SeniorExpressiveScaffold> createState() =>
      _SeniorExpressiveScaffoldState();
}

class _SeniorExpressiveScaffoldState extends State<SeniorExpressiveScaffold> {
  bool isWifi = true;
  bool isPlay = false;
  int checkIndex = 0;
  bool isFav = false;
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF),
      appBar: AppBar(
        title: const Text(
          "M3E Library Fix",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      // SingleChildScrollView soluciona el error de "overflow by X pixels"
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SectionCard(
                  title: 'ButtonGroupM3E — basic (menu overflow default)',
                  child: _demoBasic(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — scroll overflow',
                  child: _demoScroll(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — wrap layout',
                  child: _demoWrap(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — connected',
                  child: _demoConnected(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — connected with selection',
                  child: _demoConnectedSelection(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — connected, menu overflow',
                  child: _demoConnectedMenu(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — vertical, menu overflow',
                  child: _demoVertical(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — centered (expanded)',
                  child: _demoAlignedCenter(context),
                ),
                SectionCard(
                  title: 'ButtonGroupM3E — right aligned (expanded)',
                  child: _demoAlignedRight(context),
                ),
                const SizedBox(height: 20),
                Text("Button", style: Theme.of(context).textTheme.titleMedium),
                for (final shape in ButtonM3EShape.values) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '${shape.name} shape',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final size in ButtonM3ESize.values) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(
                        'size: ${size.name}',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final variant in ButtonM3EStyle.values)
                          ButtonM3E(
                            label: Text(variant.name),
                            style: variant,
                            size: size,
                            shape: shape,
                            onPressed: () {},
                          ),
                      ],
                    ),
                  ],
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(
                    'with Icon',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final variant in ButtonM3EStyle.values)
                      ButtonM3E(
                        icon: Icon(Icons.add),
                        label: Text(variant.name),
                        style: variant,
                        size: ButtonM3ESize.sm,
                        shape: ButtonM3EShape.round,
                        onPressed: () {},
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "Icon Button",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final variant in IconButtonM3EVariant.values) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      variant.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final size in IconButtonM3ESize.values)
                        IconButtonM3E(
                          icon: const Icon(Icons.favorite),
                          variant: variant,
                          size: size,
                          onPressed: () {},
                        ),
                    ],
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'with badgeValue',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Row(
                  spacing: 12,
                  children: [
                    for (final size in IconButtonM3ESize.values)
                      IconButtonM3E(
                        icon: const Icon(Icons.favorite),
                        variant: IconButtonM3EVariant.filled,
                        size: size,
                        onPressed: () {},
                        badgeValue: size.index + 1,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "Button Group",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                ButtonM3E(
                  style: .filled,
                  onPressed: () {},
                  label: const Text('Save'),
                  icon: const Icon(Icons.save),
                  size: ButtonM3ESize.md,
                ),
                ButtonGroupM3E(
                  expanded: true,
                  equalizeWidths: true,
                  wrap: true,

                  selectedIndex: selectedIndex,
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('Day'),
                      onPressed: () => setState(() => selectedIndex = 0),
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Week'),
                      onPressed: () => setState(() => selectedIndex = 1),
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Month'),
                      onPressed: () => setState(() => selectedIndex = 2),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ButtonGroupM3E(
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('One'),
                      onPressed: () {},
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Two'),
                      onPressed: () {},
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Three'),
                      onPressed: () {},
                    ),
                  ],
                  overflow: ButtonGroupM3EOverflow.menu, // default
                ),
                SliderM3E(
                  value: 0.35,
                  onChanged: (v) {},
                  divisions: 10, // discrete
                  size: .large,
                  emphasis: .primary,
                  shapeFamily: .round, // or square (expressive)
                  startIcon: const Icon(Icons.volume_mute),
                  endIcon: const Icon(Icons.volume_up),
                ),
                // Single-value slider
                SliderM3E(
                  value: 3,
                  onChanged: (v) => setState(() {}),
                  min: 0,
                  max: 100,
                  divisions: 10,
                  // label: '$value',
                ),

                // Range slider
                RangeSliderM3E(
                  values: const RangeValues(6, 7),
                  onChanged: (r) => setState(() {}),
                  min: 0,
                  max: 100,
                ),

                // Range slider
                RangeSliderM3E(
                  values: const RangeValues(0.2, 0.8),
                  onChanged: (r) {},
                  divisions: 8,
                  size: SliderM3ESize.medium,
                  emphasis: SliderM3EEmphasis.secondary,
                  shapeFamily: SliderM3EShapeFamily.square,
                ),
                IconButtonM3E(
                  variant: IconButtonM3EVariant.tonal,
                  isSelected: isFav,
                  icon: const Icon(Icons.favorite_border),
                  selectedIcon: const Icon(Icons.favorite),
                  tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
                  onPressed: () => setState(() => isFav = !isFav),
                ),

                IconButtonM3E(
                  variant: IconButtonM3EVariant.filled,
                  size: .md,
                  width: .defaultWidth,
                  icon: const Icon(Icons.mic),
                  tooltip: 'Start recording',
                  onPressed: () {},
                ),

                _section("SYSTEM CONTROLS", [
                  M3ExpressiveButton(
                    icon: Icons.wifi,
                    isSelected: isWifi,
                    morphMode: M3EMorphMode.circleToSquare,
                    onPressed: () => setState(() => isWifi = !isWifi),
                  ),
                  const SizedBox(width: 12),
                  M3ExpressiveButton(
                    icon: Icons.bluetooth,
                    isSelected: false,
                    morphMode: M3EMorphMode.circleToSquare,
                  ),
                ]),

                _section("MEDIA PLAYER", [
                  M3ExpressiveButton(
                    label: isPlay ? "Pause" : "Play",
                    icon: isPlay ? Icons.pause : Icons.play_arrow,
                    size: M3ESize.xl,
                    isSelected: isPlay,
                    morphMode: M3EMorphMode.pillToSquare,
                    activeColor: const Color(0xFF65558F),
                    onPressed: () => setState(() => isPlay = !isPlay),
                  ),
                ]),

                _section("STATE SELECTORS", [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      M3ExpressiveButton(
                        icon: Icons.close,
                        isSelected: checkIndex == 1,
                        morphMode: M3EMorphMode.organicCross,
                        activeColor: const Color(0xFF49454F),
                        onPressed: () => setState(() => checkIndex = 1),
                      ),
                      const SizedBox(width: 20),
                      M3ExpressiveButton(
                        icon: Icons.check,
                        isSelected: checkIndex == 0,
                        morphMode: M3EMorphMode.organicCheck,
                        activeColor: const Color(0xFFEADDFF),
                        activeTextColor: const Color(0xFF21005D),
                        onPressed: () => setState(() => checkIndex = 0),
                      ),
                    ],
                  ),
                ]),

                _section("FULL WIDTH ACTION (Safe)", [
                  M3ExpressiveButton(
                    label: "Make Call",
                    height: 64,
                    // El componente ahora maneja el ancho infinito internamente sin romper el layout
                    width: double.infinity,
                    activeColor: const Color(0xFFEADDFF),
                    activeTextColor: const Color(0xFF21005D),
                    isSelected: true,
                    onPressed: () {},
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _demoBasic(BuildContext context) {
    return SizedBox(
      width: 280,
      child: ButtonGroupM3E(
        actions: [
          for (final label in ['One', 'Two', 'Three', 'Four', 'Five', 'Six'])
            ButtonGroupM3EAction(label: Text(label), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _demoScroll(BuildContext context) {
    return SizedBox(
      width: 280,
      child: ButtonGroupM3E(
        overflow: ButtonGroupM3EOverflow.scroll,
        actions: [
          for (final label in ['A', 'B', 'C', 'D', 'E', 'F'])
            ButtonGroupM3EAction(
              label: Text('Item $label'),
              onPressed: () {},
              style: ButtonM3EStyle.filled,
            ),
        ],
      ),
    );
  }

  Widget _demoWrap(BuildContext context) {
    return ButtonGroupM3E(
      wrap: true,
      spacing: 8,
      runSpacing: 8,
      actions: [
        for (final i in List.generate(10, (i) => i))
          ButtonGroupM3EAction(label: Text('Wrap $i'), onPressed: () {}),
      ],
    );
  }

  Widget _demoConnected(BuildContext context) {
    return SizedBox(
      width: 300,
      child: ButtonGroupM3E(
        type: ButtonGroupM3EType.connected,
        dividerColor: Theme.of(context).colorScheme.outlineVariant,
        actions: [
          for (final label in ['Low', 'Med', 'High'])
            ButtonGroupM3EAction(
              style: ButtonM3EStyle.tonal,
              label: Text(label),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _demoConnectedSelection(BuildContext context) {
    return SizedBox(
      width: 300,
      child: ButtonGroupM3E(
        type: ButtonGroupM3EType.connected,
        dividerColor: Theme.of(context).colorScheme.outlineVariant,
        style: ButtonM3EStyle.tonal,
        selection: true,
        actions: [
          for (final label in ['Low', 'Med', 'High'])
            ButtonGroupM3EAction(label: Text(label), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _demoConnectedMenu(BuildContext context) {
    return SizedBox(
      width: 300,
      child: ButtonGroupM3E(
        type: ButtonGroupM3EType.connected,
        dividerColor: Theme.of(context).colorScheme.outlineVariant,
        style: ButtonM3EStyle.tonal,
        actions: [
          for (final label in ['One', 'Two', 'Three', 'Four', 'Five', 'Six'])
            ButtonGroupM3EAction(
              style: ButtonM3EStyle.tonal,
              label: Text(label),
              onPressed: () {},
            ),
        ],
      ),
    );
  }

  Widget _demoVertical(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ButtonGroupM3E(
        direction: Axis.vertical,
        actions: [
          for (final label in ['Top', 'Middle', 'Bottom', 'Extra'])
            ButtonGroupM3EAction(label: Text(label), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _demoAlignedCenter(BuildContext context) {
    return ButtonGroupM3E(
      expanded: true,
      linearMainAxisAlignment: MainAxisAlignment.center,
      actions: const [
        ButtonGroupM3EAction(label: Text('Center 1')),
        ButtonGroupM3EAction(label: Text('Center 2')),
        ButtonGroupM3EAction(label: Text('Center 3')),
      ],
    );
  }

  Widget _demoAlignedRight(BuildContext context) {
    return ButtonGroupM3E(
      expanded: true,
      linearMainAxisAlignment: MainAxisAlignment.end,
      overflow: ButtonGroupM3EOverflow.menu,
      actions: const [
        ButtonGroupM3EAction(label: Text('Right 1')),
        ButtonGroupM3EAction(label: Text('Right 2')),
        ButtonGroupM3EAction(label: Text('Right 3')),
        ButtonGroupM3EAction(label: Text('Right 4')),
        ButtonGroupM3EAction(label: Text('Right 5')),
      ],
    );
  }

  Widget _section(String t, List<Widget> children) => Column(
    children: [
      Text(
        t,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: Colors.grey,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 16),
      // Usamos Wrap para evitar errores de desbordamiento horizontal en Rows
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: children,
      ),
      const SizedBox(height: 50),
    ],
  );
}

/// --- COMPONENTE CORE: M3ExpressiveButton ---
enum M3ESize { xs, s, m, l, xl }

enum M3EType { filled, tonal, outlined }

enum M3EMorphMode {
  circleToSquare,
  pillToSquare,
  organicCheck,
  organicCross,
  staticCircle,
}

class M3ExpressiveButton extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final M3ESize size;
  final M3EMorphMode morphMode;
  final bool isSelected;
  final Color? activeColor;
  final Color? activeTextColor;
  final double? height;
  final double? width;

  const M3ExpressiveButton({
    super.key,
    this.label,
    this.icon,
    this.onPressed,
    this.size = M3ESize.m,
    this.morphMode = M3EMorphMode.pillToSquare,
    this.isSelected = false,
    this.activeColor,
    this.activeTextColor,
    this.height,
    this.width,
  });

  @override
  State<M3ExpressiveButton> createState() => _M3ExpressiveButtonState();
}

class _M3ExpressiveButtonState extends State<M3ExpressiveButton>
    with TickerProviderStateMixin {
  late AnimationController _morphController;
  late AnimationController _pressController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    if (widget.isSelected) _morphController.value = 1.0;
  }

  @override
  void didUpdateWidget(M3ExpressiveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      widget.isSelected
          ? _morphController.forward()
          : _morphController.reverse();
    }
  }

  @override
  void dispose() {
    _morphController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
    _pressController.forward();
    _morphController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    _pressController.reverse();
    if (!widget.isSelected) _morphController.reverse();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final style = _getStyle(widget.size);
    final double finalHeight = widget.height ?? style.height;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: () {
        setState(() => _isPressed = false);
        _pressController.reverse();
        if (!widget.isSelected) _morphController.reverse();
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([_morphController, _pressController]),
        builder: (context, child) {
          final double scale = 1.0 - (_pressController.value * 0.06);
          final BorderRadius borderRadius = _calculateShape(finalHeight);

          return Transform.scale(
            scale: scale,
            child: Container(
              width: widget.width,
              height: finalHeight,
              padding: EdgeInsets.symmetric(
                horizontal: widget.label == null ? 0 : style.padding,
              ),
              // El secreto para corregir los errores de constraints:
              constraints: BoxConstraints(
                minWidth: finalHeight,
                maxWidth: widget.width ?? double.infinity,
              ),
              decoration: BoxDecoration(
                color: Color.lerp(
                  const Color(0xFFEADDFF),
                  widget.activeColor ?? const Color(0xFF65558F),
                  _morphController.value,
                ),
                borderRadius: borderRadius,
              ),
              child: _buildContent(style),
            ),
          );
        },
      ),
    );
  }

  BorderRadius _calculateShape(double h) {
    final t = _morphController.value;
    switch (widget.morphMode) {
      case M3EMorphMode.organicCheck:
        // Morphing asimétrico para calcar el botón de Check
        return BorderRadius.only(
          topLeft: Radius.circular(lerpDouble(h / 2, h * 0.45, t)!),
          topRight: Radius.circular(lerpDouble(h / 2, h * 0.85, t)!),
          bottomLeft: Radius.circular(lerpDouble(h / 2, h * 0.95, t)!),
          bottomRight: Radius.circular(lerpDouble(h / 2, h * 0.38, t)!),
        );
      case M3EMorphMode.circleToSquare:
        return BorderRadius.circular(lerpDouble(h / 2, 16.0, t)!);
      default:
        return BorderRadius.circular(lerpDouble(100.0, 24.0, t)!);
    }
  }

  Widget _buildContent(_M3EStyle style) {
    final color = Color.lerp(
      const Color(0xFF21005D),
      widget.activeTextColor ?? Colors.white,
      _morphController.value,
    )!;
    return Row(
      mainAxisSize: MainAxisSize.min, // Evita que el Row pida ancho infinito
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null)
          Icon(widget.icon, size: style.iconSize, color: color),
        if (widget.icon != null && widget.label != null)
          const SizedBox(width: 10),
        if (widget.label != null)
          Flexible(
            // Protege contra errores de desbordamiento de texto
            child: Text(
              widget.label!,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: style.fontSize,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
      ],
    );
  }

  _M3EStyle _getStyle(M3ESize size) {
    switch (size) {
      case M3ESize.xs:
        return const _M3EStyle(
          height: 32,
          fontSize: 11,
          iconSize: 14,
          padding: 12,
        );
      case M3ESize.xl:
        return const _M3EStyle(
          height: 82,
          fontSize: 18,
          iconSize: 28,
          padding: 40,
        );
      default:
        return const _M3EStyle(
          height: 56,
          fontSize: 14,
          iconSize: 22,
          padding: 24,
        );
    }
  }
}

class _M3EStyle {
  final double height, fontSize, iconSize, padding;
  const _M3EStyle({
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.padding,
  });
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title, style: theme.textTheme.titleLarge),
            subtitle: subtitle == null ? null : Text(subtitle!),
          ),
          Material(
            color: theme.colorScheme.surfaceContainerLow,

            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ],
      ),
    );
  }
}
