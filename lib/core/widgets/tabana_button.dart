import 'package:flutter/material.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';

enum TabanaButtonVariant { primer, sekunder, transparan, destruktif }

enum TabanaControlSize {
  seluler, // 48px
  dasbor, // 40px
}

/// Tombol standar sistem desain Tabana (4 Jenis × 3 Keadaan × 2 Ukuran)
/// Referensi Figma: Node `20:16257` (02 / Pustaka Komponen: Kontrol & pengisian data)
class TabanaButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final TabanaButtonVariant variant;
  final TabanaControlSize size;
  final IconData? leadingIcon;
  final bool fullWidth;
  final bool forceHoverState;

  const TabanaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TabanaButtonVariant.primer,
    this.size = TabanaControlSize.seluler,
    this.leadingIcon,
    this.fullWidth = false,
    this.forceHoverState = false,
  });

  @override
  State<TabanaButton> createState() => _TabanaButtonState();
}

class _TabanaButtonState extends State<TabanaButton> {
  bool _isHovered = false;

  bool get _isDisabled => widget.onPressed == null;
  bool get _showHover => !_isDisabled && (_isHovered || widget.forceHoverState);

  Color _backgroundColor() {
    if (_isDisabled) {
      switch (widget.variant) {
        case TabanaButtonVariant.primer:
        case TabanaButtonVariant.destruktif:
          return TabanaColors.neutralMuted;
        case TabanaButtonVariant.sekunder:
        case TabanaButtonVariant.transparan:
          return Colors.transparent;
      }
    }

    switch (widget.variant) {
      case TabanaButtonVariant.primer:
        return _showHover ? TabanaColors.brandHover : TabanaColors.brandPrimary;
      case TabanaButtonVariant.sekunder:
        return _showHover
            ? TabanaColors.neutralBackground
            : TabanaColors.neutralSurface;
      case TabanaButtonVariant.transparan:
        return _showHover ? TabanaColors.neutralMuted : Colors.transparent;
      case TabanaButtonVariant.destruktif:
        return _showHover
            ? TabanaColors.priorityCriticalHover
            : TabanaColors.priorityCritical;
    }
  }

  Color _foregroundColor() {
    if (_isDisabled) {
      return TabanaColors.neutralTextDisabled;
    }
    switch (widget.variant) {
      case TabanaButtonVariant.primer:
      case TabanaButtonVariant.destruktif:
        return Colors.white;
      case TabanaButtonVariant.sekunder:
      case TabanaButtonVariant.transparan:
        return TabanaColors.neutralText;
    }
  }

  Border? _border() {
    if (widget.variant == TabanaButtonVariant.sekunder) {
      return Border.all(
        color: _isDisabled
            ? TabanaColors.neutralBorder
            : (_showHover
                  ? TabanaColors.neutralBorderStrong
                  : TabanaColors.neutralBorder),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.size == TabanaControlSize.seluler
        ? TabanaSpacing.mobileControlHeight
        : TabanaSpacing.dashboardControlHeight;
    final textStyle =
        (widget.size == TabanaControlSize.seluler
                ? TabanaTypography.mobileControl
                : TabanaTypography.dashboardControl)
            .copyWith(
              color: _foregroundColor(),
              fontWeight:
                  widget.variant == TabanaButtonVariant.primer ||
                      widget.variant == TabanaButtonVariant.destruktif
                  ? FontWeight.w600
                  : FontWeight.w500,
            );

    final content = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leadingIcon != null) ...[
          Icon(
            widget.leadingIcon,
            size: widget.size == TabanaControlSize.seluler ? 18 : 16,
            color: _foregroundColor(),
          ),
          const SizedBox(width: TabanaSpacing.s8),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: _isDisabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: height,
          width: widget.fullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: TabanaSpacing.s16),
          decoration: BoxDecoration(
            color: _backgroundColor(),
            borderRadius: TabanaRadius.borderInput,
            border: _border(),
          ),
          child: content,
        ),
      ),
    );
  }
}
