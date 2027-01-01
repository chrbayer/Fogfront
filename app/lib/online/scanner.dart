import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../screens/dialogs.dart';

const _channel = MethodChannel('fogfront/scanner');

/// Only the Android app has a scanner. Elsewhere players use the link.
bool get canScan => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Scans the QR code of a game. Null if there is none, in which case the
/// player already knows why.
Future<GameLink?> scanLink(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final text = await scanText(context);
  // The player went back.
  if (text == null) return null;
  final link = GameLink.parse(text);
  if (link == null && context.mounted) showMessage(context, l.scanInvalid);
  return link;
}

/// Scans any QR code. Null if the player went back, or cannot use the camera
/// and has been told so.
Future<String?> scanText(BuildContext context, {String? prompt}) async {
  final l = AppLocalizations.of(context);
  try {
    return await _channel.invokeMethod<String>('scan', prompt ?? l.scanPrompt);
  } on PlatformException catch (e) {
    debugPrint('Scanner: $e');
    if (context.mounted) showMessage(context, l.scanDenied);
    return null;
  }
}

class ScanButton extends StatelessWidget {
  const ScanButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.qr_code_scanner),
    label: Text(AppLocalizations.of(context).scan),
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
  );
}
