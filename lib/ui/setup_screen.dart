import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../metadata/metadata_provider.dart';
import '../metadata/tmdb_provider.dart';
import '../recognition/ai_recognizer.dart';
import '../services/app_services.dart';
import '../services/openrouter_login.dart';
import '../services/settings.dart';
import 'common.dart';

/// Adresse, die im TMDB-Formular als „Application URL“ eingetragen werden kann.
const _appUrl = 'https://github.com/Tobster84App/Blu-ray-Regal-Scanner';

enum AiProvider { gemini, openRouter, other }

/// Fragt vor dem Einschalten der KI, ob Fotos gesendet werden dürfen. Nennt
/// den tatsächlichen Empfänger.
Future<bool> askAiConsent(BuildContext context, String baseUrl) async {
  final l10n = context.l10n;
  final google = AiRecognizer.isGemini(baseUrl);
  final host = Uri.tryParse(baseUrl)?.host ?? baseUrl;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(google ? l10n.aiConsentTitle : l10n.aiConsentTitleOther(host)),
      content: SingleChildScrollView(
        child: Text(
          google
              ? l10n.aiConsentText
              : AiRecognizer.isOpenRouter(baseUrl)
              ? l10n.aiConsentTextOpenRouter
              : l10n.aiConsentTextOther(host),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiConsentAccept)),
      ],
    ),
  );
  return ok == true;
}

/// Einrichtung in zwei Schritten: Filmdaten (TMDB, nötig) und KI (optional).
/// Erscheint beim ersten Start und jederzeit über die Einstellungen.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.testTmdb, this.testAi, this.login, this.openUrl});

  /// Nur für Tests: Prüfung der Schlüssel ersetzen.
  final Future<void> Function(String key)? testTmdb;
  final Future<void> Function(String baseUrl, String model, String key)? testAi;

  final OpenRouterLogin? login;
  final Future<void> Function(Uri url)? openUrl;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final Settings _st = AppServices.instance.settings;
  late final _tmdb = TextEditingController(text: _st.tmdbKeyOverride);
  late final _ai = TextEditingController(text: _st.aiKey);
  late AiProvider _provider = AiRecognizer.isGemini(_st.aiBaseUrl)
      ? AiProvider.gemini
      : AiRecognizer.isOpenRouter(_st.aiBaseUrl)
      ? AiProvider.openRouter
      : AiProvider.other;
  final _code = TextEditingController();
  OpenRouterLogin? _login;
  bool _manualCode = false;
  final _url = TextEditingController();
  final _model = TextEditingController();
  int _step = 0;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_provider != AiProvider.other) return;
    _url.text = _st.aiBaseUrl;
    _model.text = _st.aiModel;
  }

  @override
  void dispose() {
    _login?.close();
    for (final c in [_tmdb, _ai, _url, _model, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> _paste(TextEditingController c) async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (text != null && mounted) setState(() => c.text = normalizeApiKey(text));
  }

  Future<void> _finish() async {
    await _st.setSetupDone();
    if (mounted) Navigator.pop(context);
  }

  void _goTo(int step) => setState(() {
    _step = step;
    _error = null;
  });

  /// Führt [check] aus und zeigt Fehler verständlich an.
  Future<bool> _verify(Future<void> Function() check) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await check();
    } on MetadataException catch (e) {
      error = e.statusCode == 401 ? l10n.setupKeyRejected : l10n.error('$e');
    } on AiException catch (e) {
      error = e.statusCode == 401 || e.statusCode == 403 ? l10n.setupKeyRejected : l10n.error('$e');
    } on Exception {
      error = l10n.setupNoConnection;
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _error = error;
    });
    return error == null;
  }

  Future<void> _checkTmdb() async {
    final key = normalizeApiKey(_tmdb.text);
    final test = widget.testTmdb ?? (k) => TmdbProvider(apiKey: () => k).testConnection();
    if (!await _verify(() => test(key))) return;
    await _st.setTmdbKeyOverride(key);
    if (mounted) _goTo(1);
  }

  Future<void> _checkAi() async {
    final l10n = context.l10n;
    final key = normalizeApiKey(_ai.text);
    final gemini = _provider == AiProvider.gemini;
    final url = gemini ? AiRecognizer.defaultBaseUrl : _url.text.trim();
    final model = gemini
        ? (AiRecognizer.isGemini(_st.aiBaseUrl) ? _st.aiModel : AiRecognizer.defaultModel)
        : _model.text.trim();
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || model.isEmpty) {
      setState(() => _error = l10n.setupOtherMissing);
      return;
    }
    // Erst fragen, dann den Dienst ansprechen.
    if (!await askAiConsent(context, url) || !mounted) return;
    final test = widget.testAi ?? (u, m, k) => AiRecognizer(baseUrl: u, model: m, apiKey: k).testConnection();
    if (!await _verify(() => test(url, model, key))) return;
    await _st.setAiConfig(baseUrl: url, model: model, key: key);
    await _st.setAiEnabled(true);
    if (!mounted) return;
    showSnack(context, l10n.aiTestOk);
    await _finish();
  }

  Future<void> _openLogin(Uri url) async {
    if (widget.openUrl != null) return widget.openUrl!(url);
    // Browserfenster über der App: danach einfach schließen.
    if (!await launchUrl(url, mode: LaunchMode.inAppBrowserView)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  /// Anmeldung bei OpenRouter; [manual] = Code selbst einfügen.
  Future<void> _startLogin({required bool manual}) async {
    final l10n = context.l10n;
    if (!await askAiConsent(context, AiRecognizer.openRouterBaseUrl) || !mounted) return;
    await _login?.close();
    final login = _login = widget.login ?? OpenRouterLogin(appName: appName);
    if (!mounted) return;
    setState(() {
      _error = null;
      _manualCode = manual;
      _code.clear();
    });
    try {
      if (manual) {
        await _openLogin(login.manualUrl);
        return;
      }
      final url = await login.start(doneText: l10n.openRouterDone);
      unawaited(
        login.code.then((c) {
          if (mounted && identical(_login, login)) _useCode(login, c);
        }),
      );
      await _openLogin(url);
    } on Exception {
      if (mounted) setState(() => _error = l10n.openRouterNoBrowser);
    }
  }

  Future<void> _cancelLogin() async {
    final login = _login;
    setState(() {
      _login = null;
      _manualCode = false;
    });
    await login?.close();
  }

  Future<void> _useCode(OpenRouterLogin login, String code) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final key = await login.exchange(code);
      final keep = AiRecognizer.isOpenRouter(_st.aiBaseUrl);
      await _st.setAiConfig(
        baseUrl: AiRecognizer.openRouterBaseUrl,
        model: keep ? _st.aiModel : AiRecognizer.openRouterModel,
        key: key,
      );
      await _st.setAiEnabled(true);
      await login.close();
      if (!mounted) return;
      showSnack(context, l10n.openRouterConnected);
      await _finish();
    } on Exception catch (e) {
      await login.close();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _login = null;
        _manualCode = false;
        _error = e is OpenRouterException ? l10n.openRouterFailed(e.message) : l10n.setupNoConnection;
      });
    }
  }

  List<Widget> _openRouterPart() {
    final l10n = context.l10n;
    final login = _login;
    return [
      _steps([l10n.openRouter1, l10n.openRouter2, l10n.openRouter3]),
      if (login == null) ...[
        _errorText(),
        FilledButton.icon(
          icon: const Icon(Icons.login),
          label: Text(l10n.openRouterLogin),
          onPressed: _busy ? null : () => _startLogin(manual: false),
        ),
        TextButton(
          onPressed: _busy ? null : () => _startLogin(manual: true),
          child: Text(l10n.openRouterManual),
        ),
      ] else ...[
        if (_manualCode) ...[
          TextField(
            controller: _code,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.openRouterCode,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: l10n.paste,
                icon: const Icon(Icons.content_paste),
                onPressed: () => _paste(_code),
              ),
            ),
          ),
          _errorText(),
          FilledButton(
            onPressed: _busy || _code.text.trim().isEmpty ? null : () => _useCode(login, _code.text),
            child: Text(l10n.openRouterUseCode),
          ),
        ] else ...[
          const SizedBox(height: 8),
          Text(l10n.openRouterWaiting),
          _errorText(),
        ],
        TextButton(onPressed: _busy ? null : _cancelLogin, child: Text(l10n.cancel)),
      ],
    ];
  }

  Widget _keyField(TextEditingController c, String label) => TextField(
    controller: c,
    autocorrect: false,
    enableSuggestions: false,
    onChanged: (_) => setState(() => _error = null),
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: context.l10n.paste,
        icon: const Icon(Icons.content_paste),
        onPressed: () => _paste(c),
      ),
    ),
  );

  /// Meldung direkt über dem Knopf, damit sie immer zu sehen ist.
  Widget _errorText() => _error == null
      ? const SizedBox(height: 16)
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        );

  Widget _steps(List<String> steps) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, s) in steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 24, child: Text('${i + 1}.')),
              Expanded(child: Text(s)),
            ],
          ),
        ),
    ],
  );

  Widget _link(String label, String url) => OutlinedButton.icon(
    icon: const Icon(Icons.open_in_new),
    label: Text(label),
    onPressed: () => _open(url),
  );

  List<Widget> _tmdbStep() {
    final l10n = context.l10n;
    return [
      Text(l10n.setupTmdbIntro),
      if (_st.hasBuildTmdbKey) ...[
        const SizedBox(height: 12),
        Text(l10n.tmdbKeyFromBuild, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
      const SizedBox(height: 16),
      _steps([l10n.setupTmdb1, l10n.setupTmdb2, l10n.setupTmdb3, l10n.setupTmdb4]),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _link(l10n.setupTmdbSignup, 'https://www.themoviedb.org/signup'),
          _link(l10n.setupTmdbKeyPage, 'https://www.themoviedb.org/settings/api'),
          OutlinedButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(l10n.setupCopyUrl),
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: _appUrl));
              if (mounted) showSnack(context, l10n.setupCopied);
            },
          ),
        ],
      ),
      const SizedBox(height: 20),
      _keyField(_tmdb, l10n.tmdbKey),
      _errorText(),
      FilledButton(
        onPressed: _busy || _tmdb.text.trim().isEmpty ? null : _checkTmdb,
        child: Text(l10n.setupCheck),
      ),
      TextButton(
        onPressed: _busy ? null : () => _goTo(1),
        child: Text(_st.tmdbApiKey.isEmpty ? l10n.setupLater : l10n.setupNext),
      ),
    ];
  }

  List<Widget> _aiStep() {
    final l10n = context.l10n;
    return [
      Text(l10n.setupAiIntro),
      const SizedBox(height: 8),
      RadioGroup<AiProvider>(
        groupValue: _provider,
        onChanged: (v) {
          if (_busy || v == null) return;
          _cancelLogin();
          setState(() {
            _provider = v;
            _ai.clear(); // Schlüssel nie an einen anderen Anbieter schicken
            _error = null;
          });
        },
        child: Column(
          children: [
            RadioListTile(
              contentPadding: EdgeInsets.zero,
              value: AiProvider.gemini,
              title: Text(l10n.setupGemini),
              subtitle: Text(l10n.setupGeminiHint),
            ),
            RadioListTile(
              contentPadding: EdgeInsets.zero,
              value: AiProvider.openRouter,
              title: const Text('OpenRouter'),
              subtitle: Text(l10n.openRouterHint),
            ),
            RadioListTile(
              contentPadding: EdgeInsets.zero,
              value: AiProvider.other,
              title: Text(l10n.setupOther),
              subtitle: Text(l10n.setupOtherHint),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (_provider == AiProvider.openRouter)
        ..._openRouterPart()
      else ...[
        if (_provider == AiProvider.gemini) ...[
          _steps([l10n.setupGemini1, l10n.setupGemini2, l10n.setupGemini3]),
          Align(alignment: Alignment.centerLeft, child: _link(l10n.aiGetKey, AiRecognizer.keyUrl)),
        ] else ...[
          TextField(
            controller: _url,
            autocorrect: false,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.aiBaseUrl,
              hintText: 'https://…/v1',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _model,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.aiModel, border: const OutlineInputBorder()),
          ),
        ],
        const SizedBox(height: 20),
        _keyField(_ai, l10n.aiKey),
        _errorText(),
        FilledButton(
          onPressed: _busy || _ai.text.trim().isEmpty ? null : _checkAi,
          child: Text(l10n.setupCheckAi),
        ),
      ],
      TextButton(onPressed: _busy ? null : _finish, child: Text(l10n.setupWithoutAi)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _step == 0 && !_busy,
      onPopInvokedWithResult: (popped, _) {
        if (popped) {
          unawaited(_st.setSetupDone());
        } else if (!_busy && _step == 1) {
          _goTo(0);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_step == 0 ? l10n.setupTmdbTitle : l10n.setupAiTitle)),
        body: SafeArea(
          child: ListView(
            key: ValueKey(_step), // jeder Schritt beginnt oben
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.setupStep(_step + 1, 2), style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              if (_busy) const LinearProgressIndicator(),
              ..._step == 0 ? _tmdbStep() : _aiStep(),
            ],
          ),
        ),
      ),
    );
  }
}
