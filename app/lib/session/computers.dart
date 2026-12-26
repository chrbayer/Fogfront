import 'package:empire_ai/empire_ai.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/foundation.dart';

/// Plays until a human is up. Runs in the background where possible, so the
/// interface stays responsive.
Future<ComputerResult> Function(ComputerTask task) runComputers = kIsWeb
    ? playComputersInSteps
    : (task) => compute(playComputers, task);

/// Lets a game go on without humans. The same as above applies.
Future<GameState> Function(PlayOnTask task) runWithoutHumans = kIsWeb
    ? (task) async {
        await Future<void>.delayed(Duration.zero);
        return playOn(task);
      }
    : (task) => compute(playOn, task);
