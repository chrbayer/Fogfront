import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/widgets.dart';
import 'package:turn_frame_scanner/turn_frame_scanner.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';

export 'package:turn_frame_scanner/turn_frame_scanner.dart';

/// Scans the QR code of a game. Null if there is none, in which case the
/// player already knows why.
Future<GameLink?> scanLink(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final text = await scanText(context, prompt: l.scanPrompt);
  // The player went back.
  if (text == null) return null;
  final link = GameLink.parse(text);
  if (link == null && context.mounted) showMessage(context, l.scanInvalid);
  return link;
}
