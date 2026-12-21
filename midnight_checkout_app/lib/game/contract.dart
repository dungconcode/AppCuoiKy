import 'dart:ui' show Offset;
import 'package:flutter/foundation.dart';
import '../ui/models/ui_models.dart';

typedef AppView = UiAppState;
typedef MoveDirection = UiDirection;
typedef GameFeedback = UiFeedbackEvent;

abstract interface class GamePort {
  ValueListenable<AppView> get view;
  Stream<GameFeedback> get feedback;
  Future<void> dispatch(GameCommand command);
  void updatePlayerPosition(String runId, Offset position);
}

sealed class GameCommand {
  const GameCommand();
}

final class ContinueSavedSessionCommand extends GameCommand {
  const ContinueSavedSessionCommand();
}

final class OpenLevelSelectCommand extends GameCommand {
  const OpenLevelSelectCommand();
}

final class OpenBestResultsCommand extends GameCommand {
  const OpenBestResultsCommand();
}

final class OpenSettingsCommand extends GameCommand {
  const OpenSettingsCommand();
}

final class CloseSettingsCommand extends GameCommand {
  const CloseSettingsCommand();
}

final class BackToMenuCommand extends GameCommand {
  const BackToMenuCommand();
}

final class CancelOverlayCommand extends GameCommand {
  const CancelOverlayCommand();
}

final class WaitCommand extends GameCommand {
  const WaitCommand();
}

final class ToggleFlashlightCommand extends GameCommand {
  const ToggleFlashlightCommand();
}

final class ArmSprintCommand extends GameCommand {
  const ArmSprintCommand();
}

final class PauseCommand extends GameCommand {
  const PauseCommand();
}

final class ResumeCommand extends GameCommand {
  const ResumeCommand();
}

final class RequestRestartCommand extends GameCommand {
  const RequestRestartCommand();
}

final class ConfirmRestartCommand extends GameCommand {
  const ConfirmRestartCommand();
}

final class RequestExitToMenuCommand extends GameCommand {
  const RequestExitToMenuCommand();
}

final class SaveAndExitToMenuCommand extends GameCommand {
  const SaveAndExitToMenuCommand();
}

final class RetrySaveCommand extends GameCommand {
  const RetrySaveCommand();
}

final class PlayNextLevelCommand extends GameCommand {
  const PlayNextLevelCommand();
}

final class ReplayCurrentLevelCommand extends GameCommand {
  const ReplayCurrentLevelCommand();
}

final class AppBackgroundedCommand extends GameCommand {
  const AppBackgroundedCommand();
}

final class AppForegroundedCommand extends GameCommand {
  const AppForegroundedCommand();
}

final class SelectLevelCommand extends GameCommand {
  const SelectLevelCommand(this.level);
  final int level;
}

final class StartLevelCommand extends GameCommand {
  const StartLevelCommand(this.level);
  final int level;
}

final class FinishShiftIntroCommand extends GameCommand {
  const FinishShiftIntroCommand();
}

final class ConfirmReplaceSessionCommand extends GameCommand {
  const ConfirmReplaceSessionCommand(this.level);
  final int level;
}

final class MoveCommand extends GameCommand {
  const MoveCommand(this.direction);
  final MoveDirection direction;
}

final class AimFlashlightCommand extends GameCommand {
  const AimFlashlightCommand(this.direction);
  final MoveDirection direction;
}

final class UpdateSettingsCommand extends GameCommand {
  const UpdateSettingsCommand({
    this.soundEnabled,
    this.vibrationEnabled,
    this.reduceMotion,
    this.language,
  });
  final bool? soundEnabled, vibrationEnabled, reduceMotion;
  final UiLanguage? language;
}

final class SelectBagSlotCommand extends GameCommand {
  const SelectBagSlotCommand(this.slotIndex);
  final int? slotIndex;
}

final class ReturnWrongItemCommand extends GameCommand {
  const ReturnWrongItemCommand();
}

final class CompleteGlitchTransitionCommand extends GameCommand {
  const CompleteGlitchTransitionCommand();
}

final class CompleteLiberationCommand extends GameCommand {
  const CompleteLiberationCommand();
}

final class SkipLiberationCommand extends GameCommand {
  const SkipLiberationCommand();
}
