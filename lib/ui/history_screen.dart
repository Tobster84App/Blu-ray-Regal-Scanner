import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../recognition/scan_record_codec.dart';
import '../services/app_services.dart';
import 'common.dart';
import 'scan_screen.dart';

/// Scan-Verlauf: frühere Scans mit Foto und Ergebnis.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _delete(BuildContext context, ScanRecord r) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.historyDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok == true) await AppServices.instance.history.delete(r);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmt = DateFormat.yMd(locale).add_Hm();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.history)),
      body: StreamBuilder<List<ScanRecord>>(
        stream: AppServices.instance.history.watchAll(),
        builder: (context, snap) {
          final items = snap.data ?? const <ScanRecord>[];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.historyEmpty, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = items[i];
              final sum = summarize(decodeResults(r.resultsJson));
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(File(r.photoPath), width: 72, height: 54, fit: BoxFit.cover,
                      cacheWidth: 200,
                      errorBuilder: (_, _, _) => const SizedBox(width: 72, height: 54, child: Icon(Icons.broken_image))),
                ),
                title: Text(fmt.format(r.createdAt)),
                subtitle: Text(
                  '${r.usedAi ? l10n.modeAi : l10n.modeOnDevice}\n'
                  '${l10n.scanSummary(sum.green, sum.yellow, sum.red, sum.grey)} · ${l10n.historyAccepted(sum.accepted)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, r),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ScanScreen.fromHistory(record: r)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
