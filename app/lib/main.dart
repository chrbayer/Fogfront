import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:empire_protocol/client.dart'
    show appScheme, errorByName, protocolVersion;

import 'frame.dart';
import 'l10n/app_localizations.dart';
import 'online/link_screen.dart';
import 'online/online_store.dart';
import 'screens/home_screen.dart';
import 'session/save_store.dart';
import 'settings.dart';
import 'texts.dart';
import 'sound/music.dart';
import 'sound/sounds.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final storage = PreferencesStorage();
  settings = AppSettings(storage);
  unawaited(
    Future.wait([sounds.start(storage), settings.ready])
        .then((_) => music.start()),
  );
  // Shown with the licenses of all other parts.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Fogfront',
    ], await rootBundle.loadString('assets/licenses/GPL-3.0.txt'));
  });
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Oswald',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Fogfront: music and sounds'],
      'The title music was generated with Stable Audio 3 Medium by '
      'Stability AI.\n\nAll other sounds, the pictures and the icon are '
      'computed by programs that belong to the source code.',
    );
  });
  final alerts = TurnAlerts.forThisDevice(
    version: protocolVersion,
    scheme: appScheme,
  );
  final online = OnlineStore(storage, alerts: alerts);
  final navigator = GlobalKey<NavigatorState>();
  runApp(
    EmpireApp(store: SaveStore(storage), online: online, navigator: navigator),
  );
  if (alerts == null) return;
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final route = linkRoute(await alerts.earlyLink(), online);
    if (route != null) unawaited(navigator.currentState?.push(route));
  });
}

class EmpireApp extends StatelessWidget {
  const EmpireApp({
    super.key,
    required this.store,
    required this.online,
    this.locale,
    this.navigator,
  });

  final SaveStore store;
  final OnlineStore online;

  /// Fixed language for tests; otherwise the device decides.
  final Locale? locale;
  final GlobalKey<NavigatorState>? navigator;

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigator,
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    // Rows that are wider than the window can be dragged with the mouse, too.
    scrollBehavior: const MaterialScrollBehavior().copyWith(
      dragDevices: PointerDeviceKind.values.toSet(),
    ),
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      FrameLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    builder: (context, child) => Frame(
      openApi: (server) => openApi(server),
      refusal: (reason) =>
          AppLocalizations.of(context).serverError(errorByName(reason)),
      publicServer: OnlineStore.publicServer,
      usualServer: online.usualServer,
      alerts: online.alerts,
      child: child!,
    ),
    // Links arrive as routes, both at the start and while the app is running.
    onGenerateInitialRoutes: (name) => [
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(store: store, online: online),
      ),
      ?linkRoute(name, online),
    ],
    onGenerateRoute: (settings) => linkRoute(settings.name, online),
    onUnknownRoute: (_) => MaterialPageRoute<void>(
      builder: (_) => HomeScreen(store: store, online: online),
    ),
  );
}
