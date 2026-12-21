import 'package:flutter/material.dart';

/// Gives any pixel-bordered chip or card a tactile keycap press feel:
/// a crisp hard pixel drop shadow that compresses as the widget shifts down.
class PixelPress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color shadowColor;
  final double depth;
  final BorderRadius borderRadius;

  const PixelPress({
    super.key,
    required this.child,
    this.onTap,
    this.shadowColor = const Color(0xFF0E0C12),
    this.depth = 3.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
  });

  @override
  State<PixelPress> createState() => _PixelPressState();
}

class _PixelPressState extends State<PixelPress> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onTap != null;
    final double offset = (_pressed && enabled) ? widget.depth : 0.0;
    final double shadowY = (_pressed && enabled) ? 0.0 : widget.depth;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 65),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, offset, 0),
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: widget.shadowColor,
                    offset: Offset(0, shadowY),
                    blurRadius: 0,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}
