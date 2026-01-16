import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(
  const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(body: SeniorLibraryPreview()),
  ),
);

/// --- TOKENS & MODELS ---

enum M3EGroupType { standard, connected }

enum M3EGroupSize { xs, s, m, l, xl }

class M3EOption {
  final String label;
  final IconData? icon;
  final IconData? activeIcon;

  const M3EOption({required this.label, this.icon, this.activeIcon});
}

/// --- LIBRARY PREVIEW ---

class SeniorLibraryPreview extends StatelessWidget {
  const SeniorLibraryPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label("TYPE: CONNECTED (Size XL - Nuestro diseño anterior)"),
          const M3ExpressiveButtonGroup(
            type: M3EGroupType.connected,
            size: M3EGroupSize.xl,

            options: [
              M3EOption(label: "8 oz"),
              M3EOption(label: "12 oz"),
              M3EOption(label: "16 oz"),
              M3EOption(label: "20 oz"),
            ],
          ),

          _divider(),
          _label("TYPE: STANDARD (Morph de Círculo a Cuadrado)"),
          const M3ExpressiveButtonGroup(
            type: M3EGroupType.standard,
            size: M3EGroupSize.l,
            spaceBetween: 12,
            innerRadius: 16,
            activeColor: Color(0xFF7D5260),
            inactiveColor: Color(0xFFFFD8E4),
            options: [
              M3EOption(label: "Bluetooth", icon: Icons.bluetooth),
              M3EOption(
                label: "Focus",
                icon: Icons.do_not_disturb_on_total_silence,
              ),
              M3EOption(label: "WiFi", icon: Icons.wifi),
            ],
          ),

          _divider(),
          _label("STANDARD - MULTI-SELECT (Sin empuje)"),
          const M3ExpressiveButtonGroup(
            type: M3EGroupType.standard,
            isMultiSelect: true,
            usePushAnimation: false,
            size: M3EGroupSize.m,
            innerRadius: 12,
            activeColor: Colors.indigo,
            options: [
              M3EOption(label: "M"),
              M3EOption(label: "T"),
              M3EOption(label: "W"),
              M3EOption(label: "T"),
              M3EOption(label: "F"),
            ],
          ),

          _divider(),
          _label("Empuje Ultra Sutil (Default 2.0)"),
          const M3ExpressiveButtonGroup(
            options: [
              M3EOption(label: "8 oz"),
              M3EOption(label: "12 oz"),
              M3EOption(label: "16 oz"),
              M3EOption(label: "20 oz"),
            ],
          ),

          _divider(),
          _label("Personalizado (Sin Animación y Más Redondo)"),
          const M3ExpressiveButtonGroup(
            usePushAnimation: true,
            height: 45,
            outerRadius: 12,
            innerRadius: 4,
            activeColor: Colors.indigo,
            inactiveColor: Color(0xFFE8EAF6),
            inactiveTextColor: Color(0xFF1A237E),
            options: [
              M3EOption(label: "M"),
              M3EOption(label: "T"),
              M3EOption(label: "W"),
              M3EOption(label: "T"),
              M3EOption(label: "F"),
            ],
          ),

          _divider(),
          _label("Sin Empuje (Solo Transformación - Spacing 20)"),
          const M3ExpressiveButtonGroup(
            expansionSpace: 2,
            height: 85,
            spaceBetween: 20,
            usePushAnimation: true,
            activeColor: Colors.teal,
            inactiveColor: Color(0xFFE0F2F1),
            inactiveTextColor: Color(0xFF004D40),
            options: [
              M3EOption(label: "Going"),
              M3EOption(label: "Not Going"),
              M3EOption(label: "Maybe"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 20),
    child: Text(
      t,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
    ),
  );

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(color: Colors.black12),
  );
}

/// --- CORE LIBRARY COMPONENT ---

class M3ExpressiveButtonGroup extends StatefulWidget {
  final List<M3EOption> options;
  final int initialIndex;
  final M3EGroupType type;
  final M3EGroupSize size;
  final bool isMultiSelect;
  final bool usePushAnimation;
  final double expansionSpace;
  final double spaceBetween;

  // Custom Overrides
  final double? height;
  final double? outerRadius;
  final double? innerRadius;

  final Color activeColor;
  final Color inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final TextStyle? textStyle;
  final Function(List<int>)? onSelectionChanged;

  const M3ExpressiveButtonGroup({
    super.key,
    required this.options,
    this.initialIndex = 0,
    this.type = M3EGroupType.connected,
    this.size = M3EGroupSize.m,
    this.isMultiSelect = false,
    this.usePushAnimation = true,
    this.expansionSpace = 2.0,
    this.spaceBetween = 3.0,
    this.height,
    this.outerRadius,
    this.innerRadius,
    this.activeColor = const Color(0xFF65558F),
    this.inactiveColor = const Color(0xFFEADDFF),
    this.activeTextColor = Colors.white,
    this.inactiveTextColor = const Color(0xFF21005D),
    this.textStyle,
    this.onSelectionChanged,
  });

  @override
  State<M3ExpressiveButtonGroup> createState() =>
      _M3ExpressiveButtonGroupState();
}

class _M3ExpressiveButtonGroupState extends State<M3ExpressiveButtonGroup>
    with SingleTickerProviderStateMixin {
  late Set<int> _selectedIndices;
  int? _pulsingIndex;
  late AnimationController _controller;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _selectedIndices = {widget.initialIndex};
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 60,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() => _pulsingIndex = null);
    });
  }

  void _handleTap(int index) {
    HapticFeedback.lightImpact(); // Feedback táctico senior
    setState(() {
      if (widget.isMultiSelect) {
        if (_selectedIndices.contains(index)) {
          if (_selectedIndices.length > 1) _selectedIndices.remove(index);
        } else {
          _selectedIndices.add(index);
        }
      } else {
        _selectedIndices = {index};
      }

      if (widget.usePushAnimation) {
        _pulsingIndex = index;
        _controller.forward(from: 0);
      }
    });
    widget.onSelectionChanged?.call(_selectedIndices.toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RESOLUCIÓN DE TOKENS: Si hay altura manual, se ignora el height del token
    final baseTokens = _M3EStyleToken.fromSize(widget.size);
    final double finalHeight = widget.height ?? baseTokens.height;

    // Escalamiento dinámico: ajusta iconos y fuentes si la altura es manual
    final scaleFactor = widget.height != null
        ? (finalHeight / baseTokens.height)
        : 1.0;

    return SizedBox(
      height: finalHeight,
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, _) {
          return Row(
            children: List.generate(widget.options.length, (i) {
              final isSelected = _selectedIndices.contains(i);
              final isPulsing = _pulsingIndex == i;
              final isLeftN = _pulsingIndex != null && i == _pulsingIndex! - 1;
              final isRightN = _pulsingIndex != null && i == _pulsingIndex! + 1;

              double flex = 100.0;
              if (widget.usePushAnimation && _pulsingIndex != null) {
                if (isPulsing)
                  flex += widget.expansionSpace * _pulseAnim.value;
                else if (isLeftN || isRightN) {
                  int neighbors =
                      (_pulsingIndex == 0 ||
                          _pulsingIndex == widget.options.length - 1)
                      ? 1
                      : 2;
                  flex -=
                      (widget.expansionSpace / neighbors) * _pulseAnim.value;
                }
              }

              return Expanded(
                flex: (flex * 10).toInt(),
                child: Padding(
                  padding: EdgeInsets.only(
                    left: i == 0 ? 0 : widget.spaceBetween,
                  ),
                  child: _M3EToggleButton(
                    option: widget.options[i],
                    isSelected: isSelected,
                    type: widget.type,
                    height: finalHeight,
                    fontSize:
                        baseTokens.fontSize *
                        (scaleFactor > 1.2 ? 1.2 : scaleFactor),
                    iconSize: baseTokens.iconSize * scaleFactor,
                    activeColor: widget.activeColor,
                    inactiveColor: widget.inactiveColor,
                    activeTextColor: widget.activeTextColor,
                    inactiveTextColor: widget.inactiveTextColor,
                    customOuter: widget.outerRadius ?? baseTokens.outerRadius,
                    customInner: widget.innerRadius ?? baseTokens.innerRadius,
                    textStyle: widget.textStyle,
                    index: i,
                    total: widget.options.length,
                    onTap: () => _handleTap(i),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _M3EToggleButton extends StatelessWidget {
  final M3EOption option;
  final bool isSelected;
  final M3EGroupType type;
  final double height;
  final double fontSize;
  final double iconSize;
  final int index;
  final int total;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final double customOuter;
  final double customInner;
  final TextStyle? textStyle;
  final VoidCallback onTap;

  const _M3EToggleButton({
    required this.option,
    required this.isSelected,
    required this.type,
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.index,
    required this.total,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onTap,
    required this.customOuter,
    required this.customInner,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius;
    if (type == M3EGroupType.standard) {
      radius = isSelected
          ? BorderRadius.circular(customInner)
          : BorderRadius.circular(100);
    } else {
      if (isSelected) {
        radius = BorderRadius.circular(100);
      } else {
        if (index == 0) {
          radius = BorderRadius.horizontal(
            left: Radius.circular(customOuter),
            right: Radius.circular(customInner),
          );
        } else if (index == total - 1) {
          radius = BorderRadius.horizontal(
            left: Radius.circular(customInner),
            right: Radius.circular(customOuter),
          );
        } else {
          radius = BorderRadius.circular(customInner);
        }
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.fastOutSlowIn,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : inactiveColor,
          borderRadius: radius,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected || option.icon != null)
                      Icon(
                        isSelected
                            ? (option.activeIcon ?? option.icon ?? Icons.check)
                            : option.icon,
                        size: iconSize,
                        color: isSelected ? activeTextColor : inactiveTextColor,
                      ),
                    if ((isSelected || option.icon != null) &&
                        option.label.isNotEmpty)
                      const SizedBox(width: 8),
                    Text(
                      option.label,
                      style: (textStyle ?? const TextStyle()).copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? activeTextColor : inactiveTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _M3EStyleToken {
  final double height;
  final double fontSize;
  final double iconSize;
  final double outerRadius;
  final double innerRadius;

  const _M3EStyleToken({
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.outerRadius,
    required this.innerRadius,
  });

  factory _M3EStyleToken.fromSize(M3EGroupSize size) {
    switch (size) {
      case M3EGroupSize.xs:
        return const _M3EStyleToken(
          height: 32,
          fontSize: 11,
          iconSize: 14,
          outerRadius: 16,
          innerRadius: 4,
        );
      case M3EGroupSize.s:
        return const _M3EStyleToken(
          height: 40,
          fontSize: 13,
          iconSize: 16,
          outerRadius: 20,
          innerRadius: 6,
        );
      case M3EGroupSize.m:
        return const _M3EStyleToken(
          height: 48,
          fontSize: 14,
          iconSize: 18,
          outerRadius: 24,
          innerRadius: 8,
        );
      case M3EGroupSize.l:
        return const _M3EStyleToken(
          height: 56,
          fontSize: 15,
          iconSize: 20,
          outerRadius: 28,
          innerRadius: 12,
        );
      case M3EGroupSize.xl:
        return const _M3EStyleToken(
          height: 72,
          fontSize: 16,
          iconSize: 24,
          outerRadius: 36,
          innerRadius: 16,
        );
    }
  }
}
