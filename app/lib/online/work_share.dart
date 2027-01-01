import 'package:empire_protocol/client.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../map/terrain_art.dart';
import '../screens/campaign_screen.dart';
import '../screens/draft_view.dart';
import '../screens/manual_screen.dart';
import '../screens/mission_scenery.dart';
import '../session/files.dart';
import '../session/workshop.dart';
import '../texts.dart';
import 'link_screen.dart';
import 'online_store.dart';

/// Puts a work on a server, and hands out the link to it.
class PublishScreen extends StatefulWidget {
  const PublishScreen(this.work, {super.key, required this.store});
  final OwnWork work;
  final OnlineStore store;

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _server = TextEditingController();
  final _password = TextEditingController();
  bool _askPassword = false;
  bool _busy = false;
  bool _loaded = false;
  Published? _published;

  OwnWork get _work => widget.work;
  Workshop get _workshop => widget.store.saves.workshop;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final server = await widget.store.lastServer();
    final published = await _workshop.published(_work.id);
    if (!mounted) return;
    setState(() {
      _server.text = '${published?.server ?? server}';
      _published = published;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _server.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final l = AppLocalizations.of(context);
    final server = serverAddress(_server.text);
    if (server == null) return showMessage(context, l.serverInvalid);
    final before = _published;
    // Kept before it is sent: if the answer gets lost, the next attempt leads
    // to the same link.
    final entry = before != null && before.server == server
        ? before
        : Published(server, newKey());
    setState(() => _busy = true);
    await _workshop.setPublished(_work.id, entry);
    if (!mounted) return;
    final changed = _work.changed;
    final code = await request(context, server, (ServerApi api) async {
      // Ask before the attempt, as wrong passwords are counted.
      if (!_askPassword && await api.needsPassword()) {
        if (mounted) setState(() => _askPassword = true);
        return null;
      }
      return api.publish(_work.toShared(), entry.key, password: _password.text);
    });
    if (code != null) {
      final done = Published(server, entry.key, code: code, at: changed);
      await _workshop.setPublished(_work.id, done);
      _published = done;
    } else {
      _published = entry;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (code != null && before?.code != null) {
      showMessage(context, l.publishedAgain);
    }
  }

  Future<void> _remove() async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.unpublish,
      text: l.unpublishQuestion,
      action: l.unpublish,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final done = await unpublish(context, widget.store, _work.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (done) _published = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final link = _published?.link;
    if (!_loaded) return Scaffold(appBar: AppBar(title: Text(l.shareByLink)));
    final isNewer =
        link != null && !_work.changed.isAtSameMomentAs(_published!.at!);
    final password = [
      if (_askPassword)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: l.serverPassword,
            ),
          ),
        ),
    ];
    if (link == null) {
      return OnlineForm(
        actions: const [ManualButton()],
        title: l.shareByLink,
        action: l.publish,
        busy: _busy,
        onSubmit: _publish,
        children: [
          Text(l.publishHint(_work.titleIn(l))),
          const SizedBox(height: 12),
          Text(l.publishPrivacy),
          const SizedBox(height: 4),
          ServerField(_server),
          ...password,
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.shareByLink)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                Text(
                  _work.titleIn(l),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Center(child: QrView('$link')),
                const SizedBox(height: 16),
                SelectableText('$link', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (canShareText)
                      FilledButton.icon(
                        icon: const Icon(Icons.share),
                        label: Text(l.shareLink),
                        onPressed: () => shareText(
                          l.shareLinkText(_work.titleIn(l), '$link'),
                        ),
                      ),
                    CopyButton(link),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l.linkHint),
                if (isNewer) ...[
                  const SizedBox(height: 16),
                  Text(l.publishedOlder),
                  ...password,
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _busy ? null : _publish,
                    child: Text(l.publishAgain),
                  ),
                ],
                const SizedBox(height: 16),
                TextButton.icon(
                  icon: const Icon(Icons.link_off),
                  label: Text(l.unpublish),
                  onPressed: _busy ? null : _remove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes the work with this [id] from the server. False if that failed, in
/// which case the player already knows why.
Future<bool> unpublish(
  BuildContext context,
  OnlineStore store,
  String id,
) async {
  final workshop = store.saves.workshop;
  final published = await workshop.published(id);
  if (published == null) return true;
  if (!context.mounted) return false;
  final done = await request(context, published.server, (ServerApi api) async {
    try {
      await api.unpublish(published.key);
    } on ServerException catch (e) {
      // It is gone already, which is just as good.
      if (e.error != ServerError.unknownWork) rethrow;
    }
    return true;
  });
  if (done == null) return false;
  await workshop.setPublished(id, null);
  return true;
}

/// What is behind a link, and the way to take it over.
class WorkScreen extends StatefulWidget {
  const WorkScreen(this.link, {super.key, required this.store});
  final WorkLink link;
  final OnlineStore store;

  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  OwnWork? _work;

  /// What this device has of the same origin.
  OwnWork? _here;
  String? _problem;

  Workshop get _workshop => widget.store.saves.workshop;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _problem = null);
    final l = AppLocalizations.of(context);
    final api = openApi(widget.link.server);
    String? problem;
    OwnWork? work, here;
    try {
      work = OwnWork.fromShared(await api.work(widget.link.code));
      here = await _workshop.load(work.id);
    } on ServerException catch (e) {
      problem = l.serverError(e.error);
    } on Unreachable {
      problem = l.unreachable;
    } on FormatException {
      problem = l.workUnreadable;
    } finally {
      api.close();
    }
    if (!mounted) return;
    setState(() {
      _work = work;
      _here = here;
      _problem = problem;
    });
  }

  Future<void> _take({bool replace = false}) async {
    final l = AppLocalizations.of(context);
    final work = _work!;
    if (replace) {
      final old = {for (final d in _here!.drafts) d.id: d.tasks};
      await _workshop.save(work);
      // The stars were for something else.
      await widget.store.saves.campaign.forget([
        for (final m in work.missions)
          if (old[m.draft.id] case final tasks? when tasks != m.draft.tasks) m,
      ]);
    } else {
      await _workshop.add(work);
    }
    if (!mounted) return;
    showMessage(context, l.workAdded(work.titleIn(l)));
    _showOwn();
  }

  void _showOwn() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => CampaignsScreen(
        widget.store.saves,
        online: widget.store,
        beginsWithOwn: true,
      ),
    ),
    (route) => route.isFirst,
  );

  Future<void> _report() async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.reportWork,
      text: l.reportWorkQuestion,
      action: l.reportNow,
    );
    if (!sure || !mounted) return;
    final done = await request(context, widget.link.server, (
      ServerApi api,
    ) async {
      await api.report(widget.link.code);
      return true;
    });
    if (done == null || !mounted) return;
    showMessage(context, l.reported);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final work = _work, problem = _problem;
    return Scaffold(
      appBar: AppBar(title: Text(l.sharedWork)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: problem != null
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        Text(problem, textAlign: TextAlign.center),
                        OutlinedButton(onPressed: _load, child: Text(l.retry)),
                      ],
                    ),
                  )
                : work == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    children: _content(l, work),
                  ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, OwnWork work) {
    final text = Theme.of(context).textTheme;
    final here = _here;
    final isSame = here != null && here.isLike(work);
    return [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 160,
          child: work.kind == WorkKind.map
              ? ColoredBox(
                  color: TerrainArt.fog,
                  child: Center(child: DraftOverview(work.draft)),
                )
              : MissionScenery(work.missions.first),
        ),
      ),
      const SizedBox(height: 16),
      Text(work.titleIn(l), style: text.titleLarge),
      const SizedBox(height: 4),
      Text(l.workDetails(work)),
      if (work.intro.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(work.intro),
      ],
      const SizedBox(height: 8),
      Text(l.sharedWorkFrom(widget.link.server.authority)),
      const SizedBox(height: 24),
      if (here == null)
        FilledButton(onPressed: _take, child: Text(l.takeWork))
      else if (isSame) ...[
        Text(l.workKnown),
        const SizedBox(height: 12),
        FilledButton(onPressed: _showOwn, child: Text(l.showOwn)),
      ] else ...[
        Text(l.workOther(here.titleIn(l))),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => _take(replace: true),
          child: Text(l.replaceWork),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: _take, child: Text(l.keepBoth)),
      ],
      const SizedBox(height: 8),
      OpenInApp.work(widget.link),
      const SizedBox(height: 16),
      Align(
        child: TextButton.icon(
          icon: const Icon(Icons.flag_outlined),
          label: Text(l.reportWork),
          onPressed: _report,
        ),
      ),
    ];
  }
}

/// Whether the device has a menu for passing on texts to other apps.
bool get canShareText =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
