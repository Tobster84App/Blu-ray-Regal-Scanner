import 'package:material_ui/material_ui.dart';

import '../data/collection_repository.dart';
import '../metadata/metadata_provider.dart';
import '../recognition/format_detector.dart';
import '../services/app_services.dart';
import 'common.dart';
import 'manual_search_sheet.dart';

/// Titel ohne Foto hinzufügen: suchen, Format wählen, übernehmen.
Future<void> addManually(BuildContext context) async {
  final hit = await showManualSearch(context);
  if (hit == null || !context.mounted) return;
  final formats = await showDialog<Set<DiscFormat>>(
    context: context,
    builder: (_) => _FormatDialog(hit: hit),
  );
  if (formats == null || !context.mounted) return;
  final s = AppServices.instance;
  final l10n = context.l10n;
  try {
    final details = await s.metadata.details(hit.id, hit.type, language: s.settings.metadataLanguage);
    final (o, _) = await s.repository.addOrMerge(details, formats: formats);
    if (!context.mounted) return;
    showSnack(context, l10n.addedCount(
        o == AddOutcome.created ? 1 : 0, o == AddOutcome.merged ? 1 : 0, o == AddOutcome.unchanged ? 1 : 0));
  } on Exception catch (e) {
    if (context.mounted) showSnack(context, l10n.error('$e'));
  }
}

class _FormatDialog extends StatefulWidget {
  const _FormatDialog({required this.hit});
  final SearchHit hit;

  @override
  State<_FormatDialog> createState() => _FormatDialogState();
}

class _FormatDialogState extends State<_FormatDialog> {
  final _formats = {DiscFormat.bluray};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.hit.label),
      content: Wrap(spacing: 8, children: [
        for (final f in DiscFormat.values)
          FilterChip(
            label: Text(formatLabel(context, f)),
            selected: _formats.contains(f),
            onSelected: (v) => setState(() => v ? _formats.add(f) : _formats.remove(f)),
          ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _formats.isEmpty ? null : () => Navigator.pop(context, _formats),
          child: Text(l10n.accept),
        ),
      ],
    );
  }
}
