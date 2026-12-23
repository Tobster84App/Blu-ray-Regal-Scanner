import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../recognition/format_detector.dart';
import '../recognition/matcher.dart';
import '../services/app_services.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String formatLabel(BuildContext context, DiscFormat f) => switch (f) {
      DiscFormat.dvd => context.l10n.formatDvd,
      DiscFormat.bluray => context.l10n.formatBluray,
      DiscFormat.uhd => context.l10n.formatUhd,
    };

Color statusColor(MatchStatus s) => switch (s) {
      MatchStatus.green => const Color(0xFF2E7D32),
      MatchStatus.yellow => const Color(0xFFF9A825),
      MatchStatus.red => const Color(0xFFC62828),
      MatchStatus.grey => const Color(0xFF9E9E9E),
    };

/// Poster mit Platzhalter. Mit [keep] wird das Bild auf dem Gerät gespeichert
/// und ist auch offline da (nur für Filme der Sammlung, nicht für Suchtreffer).
class Poster extends StatefulWidget {
  const Poster({super.key, required this.url, this.width, this.height, this.keep = false});

  final String? url;
  final double? width;
  final double? height;
  final bool keep;

  @override
  State<Poster> createState() => _PosterState();
}

class _PosterState extends State<Poster> {
  Future<File?>? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Poster old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url || old.keep != widget.keep) _load();
  }

  void _load() {
    final url = widget.url;
    _file = widget.keep && url != null ? AppServices.instance.posters?.get(url) : null;
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.url;
    final placeholder = Container(
      width: widget.width,
      height: widget.height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.movie_outlined),
    );
    if (url == null) return placeholder;
    Widget sized(double shown) {
      // Nur so groß dekodieren wie angezeigt: spart bei vielen Postern Speicher.
      final px = (shown * MediaQuery.devicePixelRatioOf(context)).ceil();
      Widget image(ImageProvider p) => Image(
            image: ResizeImage(p, width: px, policy: ResizeImagePolicy.fit),
            width: widget.width,
            height: widget.height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => placeholder,
          );
      final file = _file;
      if (file == null) return image(NetworkImage(url));
      return FutureBuilder<File?>(
        future: file,
        builder: (_, snap) => snap.data == null ? placeholder : image(FileImage(snap.data!)),
      );
    }

    final width = widget.width;
    if (width != null) return sized(width);
    return LayoutBuilder(builder: (_, box) => sized(box.maxWidth.isFinite ? box.maxWidth : 300));
  }
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
