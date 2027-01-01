import 'package:empire_protocol/client.dart';

import '../frame.dart';
import '../session/save_store.dart';

/// How servers are reached. Tests replace these.
ServerApi Function(Uri server) openApi = ServerApi.new;
GameConnection Function(Uri server, String ticket) openConnection =
    GameConnection.new;

/// Keeps the tickets of this device and what was last typed into the forms.
class OnlineStore extends TicketStore {
  OnlineStore(super.storage, {super.alerts})
    : saves = SaveStore(storage),
      // The web version belongs to the server it comes from.
      super(usualServer: webServer ?? publicServer);

  /// Where games go that are played to their end on this device.
  final SaveStore saves;

  /// Open to everyone. Any other server can be chosen in the app.
  static final publicServer = Uri.parse('https://fogfront.criby.de/');
}
