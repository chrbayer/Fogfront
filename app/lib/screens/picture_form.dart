import 'dart:math';

import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/campaign.dart';
import '../session/picture.dart';
import '../session/workshop.dart';
import '../texts.dart';
import '../theme.dart';
import 'map_form.dart';
import 'mission_scenery.dart';

/// Puts the picture of a mission together.
class PictureForm extends StatefulWidget {
  const PictureForm(this.draft, {super.key});
  final Draft draft;

  static Future<void> open(BuildContext context, Draft draft) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => PictureForm(draft)),
  );

  @override
  State<PictureForm> createState() => _PictureFormState();
}

class _PictureFormState extends State<PictureForm> {
  static final _dice = Random();
  Draft get _d => widget.draft;

  void _put(Picture? picture) => setState(() => _d.picture = picture);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _d.shown;
    Widget choice<T>(
      String heading,
      List<T> values,
      String Function(T) name,
      bool Function(T) isChosen,
      void Function(T) onChosen,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormHeading(heading),
        Wrap(
          spacing: 8,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text(name(v)),
                showCheckmark: false,
                selected: p.like == null && isChosen(v),
                onSelected: (_) => onChosen(v),
              ),
          ],
        ),
      ],
    );
    Widget unit(
      String label,
      UnitType? value,
      ValueChanged<UnitType?> onChanged,
    ) => DropdownButtonFormField<UnitType?>(
      key: ValueKey((label, value)),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
      ),
      items: [
        DropdownMenuItem(child: Text(l.none)),
        for (final t in UnitType.values)
          if (t != UnitType.supply)
            DropdownMenuItem(
              value: t,
              child: Text(l.unitName(t), overflow: TextOverflow.ellipsis),
            ),
      ],
      onChanged: onChanged,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pictureHeading),
        actions: [
          IconButton(
            icon: const Icon(Icons.casino_outlined),
            tooltip: l.pictureRoll,
            onPressed: () => _put(Picture.suggest(_d, _dice)),
          ),
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            tooltip: l.pictureSuggest,
            disabledColor: paper.withValues(alpha: 0.35),
            onPressed: _d.picture == null ? null : () => _put(null),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                // Stays in sight while everything else scrolls.
                AspectRatio(aspectRatio: 2.2, child: PictureView(p)),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    children: [
                      choice(
                        l.pictureTime,
                        PictureTime.values,
                        l.pictureTimeName,
                        (v) => v == p.time,
                        (v) => _put(p.copyWith(time: v)),
                      ),
                      choice(
                        l.picturePlace,
                        PicturePlace.values,
                        l.picturePlaceName,
                        (v) => v == p.place,
                        (v) => _put(p.copyWith(place: v)),
                      ),
                      choice(
                        l.pictureSky,
                        PictureSky.values,
                        l.pictureSkyName,
                        (v) => v == p.sky,
                        (v) => _put(p.copyWith(sky: v)),
                      ),
                      FormHeading(l.pictureExtras),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final e in PictureExtra.values)
                            FilterChip(
                              label: Text(l.pictureExtraName(e)),
                              selected: p.like == null && p.extras.contains(e),
                              onSelected: (on) => _put(
                                p.copyWith(
                                  extras: on
                                      ? {...p.extras, e}
                                      : ({...p.extras}..remove(e)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      FormHeading(l.pictureUnits),
                      unit(
                        l.pictureFront,
                        p.front,
                        (t) => _put(p.copyWith(front: () => t)),
                      ),
                      const SizedBox(height: 12),
                      unit(
                        l.pictureBack,
                        p.back,
                        (t) => _put(p.copyWith(back: () => t)),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _put(p.copyWith(seed: _dice.nextInt(1000))),
                        icon: const Icon(Icons.landscape_outlined),
                        label: Text(l.pictureShape),
                      ),
                      FormHeading(l.pictureOfGame),
                      SizedBox(
                        height: 84,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: MissionId.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final id = MissionId.values[i];
                            return Semantics(
                              button: true,
                              selected: p.like == id,
                              label: l.missionText(id).name,
                              child: InkWell(
                                onTap: () => _put(Picture(like: id)),
                                child: Container(
                                  width: 160,
                                  foregroundDecoration: BoxDecoration(
                                    border: Border.all(
                                      width: 3,
                                      color: p.like == id
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: MissionScenery(id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
