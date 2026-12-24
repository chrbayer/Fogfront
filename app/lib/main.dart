import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'online/link_screen.dart';
import 'online/online_store.dart';
import 'screens/home_screen.dart';
import 'session/save_store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final storage = PreferencesStorage();
  runApp(EmpireApp(store: SaveStore(storage), online: OnlineStore(storage)));
}

class EmpireApp extends StatelessWidget {
  const EmpireApp({
    super.key,
    required this.store,
    required this.online,
    this.locale,
  });

  final SaveStore store;
  final OnlineStore online;

  /// Fixed language for tests; otherwise the device decides.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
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
