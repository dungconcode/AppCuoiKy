import 'package:material_ui/material_ui.dart';

import '../board/grid_motion.dart';
import '../models/ui_models.dart';
import 'virtual_joystick.dart';
import '../theme/app_strings.dart';
import '../theme/app_theme.dart';
import 'mc_asset_image.dart';

class GameplayControlsDeck extends StatefulWidget {
  const GameplayControlsDeck({
    super.key,
    required this.snapshot,
    required this.onJoystick,
    required this.onPulse,
    required this.onWait,
    required this.onToggleFlashlight,
    required this.onAimFlashlight,
    required this.onArmSprint,
    this.language = UiLanguage.en,
  });

  final UiBoardSnapshot snapshot;
  final ValueChanged<JoystickInput?> onJoystick;
  final ValueChanged<UiDirection> onPulse;
  final VoidCallback onWait;
  final VoidCallback onToggleFlashlight;
  final ValueChanged<UiDirection> onAimFlashlight;
  final VoidCallback onArmSprint;
  final UiLanguage language;

  @override
  State<GameplayControlsDeck> createState() => _GameplayControlsDeckState();
}

class _GameplayControlsDeckState extends State<GameplayControlsDeck> {
  bool _holdingFlashlight = false;
  bool _aimedWhileHolding = false;

  JoystickInput? _lastInput;
  @override
  void didUpdateWidget(covariant GameplayControlsDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.snapshot.inputLocked) {
      _lastInput = null;
      _holdingFlashlight = false;
      _aimedWhileHolding = false;
    }
  }

  void _steer(JoystickInput? input) {
    final lastDirection = _lastInput?.direction;
    _lastInput = input;
    if (_holdingFlashlight) {
      if (input != null && input.direction != lastDirection) {
        _aimedWhileHolding = true;
        widget.onAimFlashlight(input.direction);
      }
    } else {
      widget.onJoystick(input);
    }
  }

  void _pulse(UiDirection direction) {
    if (_holdingFlashlight) {
      _aimedWhileHolding = true;
      widget.onAimFlashlight(direction);
    } else if (!widget.snapshot.isSlowed) {
      widget.onPulse(direction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = widget.snapshot;
    final disabled = snap.inputLocked;
    final hauntedAbilitiesEnabled =
        !disabled && (!snap.isTwoPhase || snap.phase == UiShiftPhase.haunted);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 434;
        final shortSide = MediaQuery.sizeOf(context).shortestSide;
        final joystickSize = (shortSide * MovementConfig.joystickSizeFraction)
            .clamp(76.0, 160.0);
        final inset = constraints.maxWidth < 340
            ? 4.0
            : compact
                ? 10.0
                : 14.0;
        final available = constraints.maxWidth -
            2 * inset -
            joystickSize -
            (compact ? 12 : 16);
        final actionWidth = (available / 3).clamp(48.0, compact ? 64.0 : 74.0);
        final actionHeight = compact ? 66.0 : 74.0;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: compact ? 6 : 8,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: <Widget>[
              VirtualJoystick(
                diameter: joystickSize,
                enabled: !disabled,
                aiming: _holdingFlashlight,
                onInput: _steer,
                onPulse: _pulse,
              ),
              // Bottom-right: Flashlight, Sprint, Wait
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _FlashlightButton(
                    width: actionWidth,
                    height: actionHeight,
                    charges: snap.flashlightCharges,
                    maxCharges: snap.flashlightMaxCharges,
                    isOn: snap.flashlightOn,
                    isHolding: _holdingFlashlight,
                    enabled: hauntedAbilitiesEnabled && snap.canToggleFlashlight,
                    label: _holdingFlashlight
                        ? AppStrings.of(widget.language).btnAimLight
                        : AppStrings.of(widget.language).btnFlashlight,
                    onActivate: widget.onToggleFlashlight,
                    onHoldStart: () {
                      if (!hauntedAbilitiesEnabled || _holdingFlashlight) return;
                      widget.onJoystick(null);
                      final direction = _lastInput?.direction;
                      if (direction != null) widget.onAimFlashlight(direction);
                      setState(() {
                        _holdingFlashlight = true;
                        _aimedWhileHolding = direction != null;
                      });
                    },
                    onHoldEnd: () {
                      final shouldToggle = !_aimedWhileHolding;
                      setState(() {
                        _holdingFlashlight = false;
                        _aimedWhileHolding = false;
                      });
                      if (hauntedAbilitiesEnabled &&
                          shouldToggle &&
                          snap.canToggleFlashlight) {
                        widget.onToggleFlashlight();
                      }
                      if (!disabled) widget.onJoystick(_lastInput);
                    },
                    onHoldCancel: () {
                      setState(() {
                        _holdingFlashlight = false;
                        _aimedWhileHolding = false;
                      });
                      if (!disabled) widget.onJoystick(_lastInput);
                    },
                  ),
                  SizedBox(width: compact ? 6 : 8),
                  _ActionTileButton(
                    key: const Key('btn_sprint'),
                    width: actionWidth,
                    height: actionHeight,
                    iconName: 'sprint',
                    iconColor: AppColors.goldLight,
                    label: AppStrings.of(widget.language).btnSprint,
                    badgeText: snap.sprintState == UiSprintState.used
                        ? '0'
                        : snap.sprintState == UiSprintState.secondStep
                            ? '1/2'
                            : '1',
                    active: snap.sprintState == UiSprintState.armed ||
                        snap.sprintState == UiSprintState.secondStep,
                    enabled: hauntedAbilitiesEnabled &&
                        !snap.isSlowed &&
                        snap.canArmSprint,
                    semanticLabel: AppStrings.of(widget.language).btnSprint,
                    onTap: widget.onArmSprint,
                  ),
                  SizedBox(width: compact ? 6 : 8),
                  _ActionTileButton(
                    key: const Key('btn_wait'),
                    width: actionWidth,
                    height: actionHeight,
                    iconName: 'wait',
                    iconColor: AppColors.light,
                    label: AppStrings.of(widget.language).btnWait,
                    badgeText: '∞',
                    active: false,
                    enabled: !disabled && !snap.isSlowed && snap.canWait,
                    semanticLabel: AppStrings.of(widget.language).btnWait,
                    onTap: widget.onWait,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FlashlightButton extends StatelessWidget {
  const _FlashlightButton({
    required this.width,
    required this.height,
    required this.charges,
    required this.maxCharges,
    required this.isOn,
    required this.isHolding,
    required this.enabled,
    required this.label,
    required this.onActivate,
    required this.onHoldStart,
    required this.onHoldEnd,
    required this.onHoldCancel,
  });

  final double width;
  final double height;
  final int charges;
  final int maxCharges;
  final bool isOn;
  final bool isHolding;
  final bool enabled;
  final String label;
  final VoidCallback onActivate;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;
  final VoidCallback onHoldCancel;

  @override
  Widget build(BuildContext context) {
    final highlighted = isOn || isHolding;
    return Semantics(
      onTap: enabled ? onActivate : null,
      button: true,
      enabled: enabled,
      label: '$label $charges/$maxCharges',
      child: Opacity(
        opacity: enabled ? 1.0 : 0.42,
        child: Listener(
          key: const Key('btn_flashlight'),
          onPointerDown: enabled ? (_) => onHoldStart() : null,
          onPointerUp: enabled ? (_) => onHoldEnd() : null,
          onPointerCancel: enabled ? (_) => onHoldCancel() : null,
          child: _ActionTileSurface(
            width: width,
            height: height,
            iconName: 'flashlight',
            iconColor:
                highlighted ? AppColors.goldLight : const Color(0xFFD0F0EC),
            label: label,
            badgeText: '$charges/$maxCharges',
            active: highlighted,
          ),
        ),
      ),
    );
  }
}

class _ActionTileButton extends StatelessWidget {
  const _ActionTileButton({
    super.key,
    required this.width,
    required this.height,
    required this.iconName,
    required this.iconColor,
    required this.label,
    required this.badgeText,
    required this.active,
    required this.enabled,
    required this.semanticLabel,
    required this.onTap,
  });

  final double width;
  final double height;
  final String iconName;
  final Color iconColor;
  final String label;
  final String badgeText;
  final bool active;
  final bool enabled;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: '$semanticLabel, $badgeText',
      child: Opacity(
        opacity: enabled ? 1.0 : 0.42,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: _ActionTileSurface(
            width: width,
            height: height,
            iconName: iconName,
            iconColor: iconColor,
            label: label,
            badgeText: badgeText,
            active: active,
          ),
        ),
      ),
    );
  }
}

class _ActionTileSurface extends StatelessWidget {
  const _ActionTileSurface({
    required this.width,
    required this.height,
    required this.iconName,
    required this.iconColor,
    required this.label,
    required this.badgeText,
    required this.active,
  });

  final double width;
  final double height;
  final String iconName;
  final Color iconColor;
  final String label;
  final String badgeText;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height + 12,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: <Widget>[
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.teal.withValues(alpha: 0.85)
                  : AppColors.actionBtnFill.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppColors.goldLight : AppColors.glassRim,
                width: active ? 2.0 : 1.4,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                McIcon(iconName, size: width * 0.44, color: iconColor),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.light,
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: active ? AppColors.goldLight : AppColors.badgePillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.badgePillRim, width: 1.2),
              ),
              child: Text(
                badgeText,
                style: AppTypography.metric(12, color: AppColors.tealDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
