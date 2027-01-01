import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../settings.dart';

/// Only phones can do it. The settings of Android have the last word.
bool get canVibrate =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

enum Vibration { turn, fight, loss }

void vibrate(Vibration? kind) {
  if (kind == null || !canVibrate || !settings[Setting.vibration]) return;
  unawaited(switch (kind) {
    Vibration.turn => HapticFeedback.lightImpact(),
    Vibration.fight => HapticFeedback.mediumImpact(),
    Vibration.loss => HapticFeedback.heavyImpact(),
  });
}

/// What [player] feels of [events]: a loss more than any other fight.
Vibration? vibrationFor(List<GameEvent> events, int player) {
  Vibration? result;
  for (final e in events) {
    switch (e) {
      case Combat():
        if ((e.attackerWon ? e.defenderOwner : e.attackerOwner) == player) {
          return Vibration.loss;
        }
        if (e.attackerOwner == player || e.defenderOwner == player) {
          result = Vibration.fight;
        }
      case NuclearStrike(:final worked):
        if (worked) return Vibration.loss;
        result = Vibration.fight;
      case Shelled():
        if (e.targetOwner == player) {
          if (e.destroyed) return Vibration.loss;
          result = Vibration.fight;
        } else if (e.shooterOwner == player) {
          result = Vibration.fight;
        }
      case MineStruck():
        if (e.owner == player) {
          if (e.destroyed) return Vibration.loss;
          result = Vibration.fight;
        }
      case CityAttacked():
        if (e.previousOwner == player && e.attackerOwner != player) {
          if (e.result != CityAttackResult.repelled) return Vibration.loss;
          result = Vibration.fight;
        } else if (e.attackerOwner == player) {
          result = Vibration.fight;
        }
      case SiegeChanged(:final owner, :final stage):
        if (owner == player && stage != SiegeStage.broken) {
          result = Vibration.fight;
        }
      case UnitLost(:final reason) when reason != LossReason.disbanded:
        return Vibration.loss;
      default:
    }
  }
  return result;
}
