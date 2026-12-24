import 'package:empire_ai/empire_ai.dart';
import 'package:flutter/foundation.dart';

/// Plays until a human is up. Runs in the background where possible, so the
/// interface stays responsive.
Future<ComputerResult> Function(ComputerTask task) runComputers = kIsWeb
    ? playComputersInSteps
    : (task) => compute(playComputers, task);
