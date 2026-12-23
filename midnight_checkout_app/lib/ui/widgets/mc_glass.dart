import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'mc_asset_image.dart';

/// Flat, square panel of the camera interface.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.fillColor = AppColors.inkDeep,
    this.fillOpacity = 0.86,
    this.rimColor = AppColors.line,
    this.padding,
  });

  final Widget child;
  final Color fillColor;
  final double fillOpacity;
  final Color rimColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: fillColor.withValues(alpha: fillOpacity),
      border: Border.all(color: rimColor, width: 1.5),
    ),
    child: child,
  );
}

enum McButtonVariant { primary, secondary, danger }

/// Standard interactive button honoring the 48 dp minimum touch target,
/// Vietnamese typography, and screen-reader Semantics.
class McButton extends StatelessWidget {
  const McButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.detail,
    this.iconName,
    this.variant = McButtonVariant.secondary,
    this.semanticLabel,
  });

  final String label;

  /// Second, smaller line under [label].
  final Widget? detail;
  final VoidCallback? onPressed;
  final String? iconName;
  final McButtonVariant variant;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final primary = variant == McButtonVariant.primary;
    final ink = switch (variant) {
      McButtonVariant.primary => AppColors.inkDeep,
      McButtonVariant.secondary => AppColors.paper,
      McButtonVariant.danger => AppColors.dangerText,
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Material(
          color: primary
              ? AppColors.mint
              : AppColors.inkDeep.withValues(alpha: .82),
          shape: primary
              ? const RoundedRectangleBorder()
              : const RoundedRectangleBorder(
                  side: BorderSide(color: AppColors.line, width: 1.5),
                ),
          child: InkWell(
            onTap: onPressed,
            splashColor: ink.withValues(alpha: .16),
            highlightColor: ink.withValues(alpha: .10),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: primary ? 58 : 50),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Row(
                  children: <Widget>[
                    if (iconName != null) ...<Widget>[
                      McIcon(iconName!, size: 20, color: ink),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.heading(18, color: ink),
                          ),
                          if (detail != null) detail!,
                        ],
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

/// Sawtooth receipt bottom edge matching `level_complete.png` & `all_levels_completed.png`.
class ReceiptEdgeClipper extends CustomClipper<Path> {
  const ReceiptEdgeClipper({this.toothWidth = 14, this.toothHeight = 8});

  final double toothWidth;
  final double toothHeight;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - toothHeight);

    var x = size.width;
    while (x > 0) {
      final nextX = (x - toothWidth).clamp(0.0, size.width);
      final midX = (x + nextX) / 2;
      path
        ..lineTo(midX, size.height)
        ..lineTo(nextX, size.height - toothHeight);
      x = nextX;
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant ReceiptEdgeClipper oldClipper) =>
      oldClipper.toothWidth != toothWidth ||
      oldClipper.toothHeight != toothHeight;
}
