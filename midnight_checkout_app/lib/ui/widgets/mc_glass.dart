import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/ui_assets.dart';
import 'mc_asset_image.dart';

/// Frosted glass container matching `render_gameplay.py` (`glass()`).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 14,
    this.fillColor = AppColors.glassFill,
    this.fillOpacity = 0.58,
    this.rimColor = AppColors.glassRim,
    this.padding,
  });

  final Widget child;
  final double borderRadius;
  final Color fillColor;
  final double fillOpacity;
  final Color rimColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fillColor.withValues(alpha: fillOpacity),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: rimColor.withValues(alpha: rimColor.a * .75)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x22041016),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

enum McButtonVariant {
  primary,
  secondary,
  pauseResume,
  pauseSecondary,
  pauseLeave
}

/// Standard interactive button honoring the 48 dp minimum touch target,
/// Vietnamese typography, and screen-reader Semantics.
class McButton extends StatelessWidget {
  const McButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.iconName,
    this.variant = McButtonVariant.secondary,
    this.height = 52,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? iconName;
  final McButtonVariant variant;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final effectiveHeight =
        height < AppTheme.minTouchTarget ? AppTheme.minTouchTarget : height;

    late final Gradient gradient;
    late final Color borderColor;
    late final Color textColor;

    switch (variant) {
      case McButtonVariant.primary:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF7BE7C4), Color(0xFF56CAA7)],
        );
        borderColor = const Color(0xFFB3F7E1);
        textColor = AppColors.ink;
      case McButtonVariant.secondary:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF284D5B), Color(0xFF1A3642)],
        );
        borderColor = const Color(0xFF6B9BA4);
        textColor = AppColors.paperWarm;
      case McButtonVariant.pauseResume:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF44C29E), Color(0xFF1B6D64)],
        );
        borderColor = const Color(0xFF92E9CF);
        textColor = const Color(0xFFECF9F6);
      case McButtonVariant.pauseSecondary:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF3E7A91), Color(0xFF204256)],
        );
        borderColor = const Color(0xFF6FB4C2);
        textColor = const Color(0xFFECF9F6);
      case McButtonVariant.pauseLeave:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF506F82), Color(0xFF3C3A4A)],
        );
        borderColor = const Color(0xFFB296A2);
        textColor = AppColors.pauseLeaveText;
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              height: effectiveHeight,
              decoration: BoxDecoration(
                gradient: gradient,
                image: DecorationImage(
                  fit: BoxFit.fill,
                  image: AssetImage(switch (variant) {
                    McButtonVariant.primary => enabled
                        ? UiAssets.btnPrimaryNormal
                        : UiAssets.btnPrimaryDisabled,
                    McButtonVariant.secondary => enabled
                        ? UiAssets.btnSecondaryNormal
                        : UiAssets.btnSecondaryDisabled,
                    McButtonVariant.pauseResume => UiAssets.pauseBtnResume,
                    McButtonVariant.pauseSecondary =>
                      UiAssets.pauseBtnSecondary,
                    McButtonVariant.pauseLeave => UiAssets.pauseBtnLeave,
                  }),
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (iconName != null) ...<Widget>[
                      McIcon(
                        iconName!,
                        size: 22,
                        color: variant == McButtonVariant.primary
                            ? AppColors.ink
                            : textColor,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heading(18, color: textColor),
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
