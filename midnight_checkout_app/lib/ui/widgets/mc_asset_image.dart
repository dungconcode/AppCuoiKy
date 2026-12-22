import 'package:material_ui/material_ui.dart';

/// Displays a bundled asset PNG when available, falling back cleanly to
/// [fallback] when running isolated widget tests without bundled assets.
class McAssetImage extends StatelessWidget {
  const McAssetImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.colorBlendMode,
    this.fallback,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final BlendMode? colorBlendMode;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: colorBlendMode,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) {
        if (fallback != null) return fallback!;
        return SizedBox(width: width, height: height);
      },
    );
  }
}

/// Maps UI icon names (`play`, `flag`, `trophy`, `settings`, `pause`, etc.)
/// to bundled `assets/ui/icons/icon_<name>.png` with a Material icon fallback.
class McIcon extends StatelessWidget {
  const McIcon(
    this.name, {
    super.key,
    this.size = 22,
    this.color,
  });

  final String name;
  final double size;
  final Color? color;

  IconData _fallbackIcon() {
    switch (name) {
      case 'play':
        return Icons.arrow_forward_rounded;
      case 'flag':
        return Icons.flag_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'settings':
        return Icons.settings_rounded;
      case 'pause':
        return Icons.pause_rounded;
      case 'timer':
        return Icons.timer_outlined;
      case 'steps':
        return Icons.directions_walk_rounded;
      case 'basket':
        return Icons.shopping_basket_rounded;
      case 'flashlight':
        return Icons.flashlight_on_rounded;
      case 'sprint':
        return Icons.bolt_rounded;
      case 'wait':
        return Icons.hourglass_bottom_rounded;
      case 'up':
        return Icons.arrow_upward_rounded;
      case 'down':
        return Icons.arrow_downward_rounded;
      case 'left':
        return Icons.arrow_back_rounded;
      case 'right':
        return Icons.arrow_forward_rounded;
      case 'restart':
        return Icons.refresh_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'back':
        return Icons.arrow_back_rounded;
      case 'next':
        return Icons.arrow_forward_rounded;
      case 'logout':
      case 'exit':
        return Icons.logout_rounded;
      case 'sound_on':
        return Icons.volume_up_rounded;
      case 'sound_off':
        return Icons.volume_off_rounded;
      case 'vibration_on':
      case 'vibration_off':
        return Icons.vibration_rounded;
      case 'motion':
        return Icons.motion_photos_off_rounded;
      case 'lock':
        return Icons.lock_outline_rounded;
      case 'check':
      case 'success':
        return Icons.check_circle_outline_rounded;
      case 'warning':
        return Icons.warning_amber_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (name == 'wait' || name == 'logout') {
      return Icon(_fallbackIcon(), size: size, color: color ?? Colors.white);
    }
    return McAssetImage(
      'assets/ui/icons/icon_$name.png',
      width: size,
      height: size,
      color: color,
      colorBlendMode: color != null ? BlendMode.srcIn : null,
      fallback: Icon(_fallbackIcon(), size: size, color: color ?? Colors.white),
    );
  }
}
