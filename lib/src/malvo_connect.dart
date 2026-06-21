import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'malvo_connect_event.dart';
import 'malvo_connect_options.dart';

/// JavaScript channel name the hosted widget posts to (see the frontend's
/// `postToOpener` — it forwards every `malvo:*` message to
/// `window.MalvoConnect.postMessage`).
const String _kChannelName = 'MalvoConnect';

/// Drop-in Malvo Connect widget for Flutter — the 1:1 equivalent of
/// `flutter_pluggy_connect`'s `PluggyConnect`.
///
/// Renders the hosted Connect Widget (`{baseUrl}/connect?token=...`) inside a
/// [WebViewWidget] and bridges its `postMessage` events to Dart callbacks.
/// Place it wherever you like (full screen, modal, bottom sheet) — it is just
/// a widget, exactly like the Pluggy package.
///
/// ```dart
/// MalvoConnect(
///   connectToken: token,
///   onSuccess: (data) => debugPrint('item: ${data['item']['id']}'),
///   onError: (error) => debugPrint('error: ${error['code']}'),
///   onClose: () => Navigator.of(context).pop(),
/// )
/// ```
class MalvoConnect extends StatefulWidget {
  const MalvoConnect({
    super.key,
    required this.connectToken,
    this.baseUrl = 'https://app.malvo.io',
    this.includeSandbox = false,
    this.updateItem,
    this.connectorTypes,
    this.connectorIds,
    this.countries,
    this.language,
    this.selectedConnectorId,
    this.oauthRedirectScheme,
    this.onSuccess,
    this.onError,
    this.onOpen,
    this.onClose,
    this.onEvent,
    this.loadingBuilder,
  });

  /// The 30-minute Connect Token minted by your backend (`POST /connect_token`).
  final String connectToken;

  /// Origin serving the hosted widget (the malvo-web `FRONTEND_URL`).
  /// Override for staging/local (e.g. `http://10.0.2.2:5173` on Android emu).
  final String baseUrl;

  /// Show sandbox connectors (development only).
  final bool includeSandbox;

  /// Existing item id to drive an update flow. The [connectToken] must have
  /// been minted with the same `itemId`.
  final String? updateItem;

  /// Restrict the institution list by type, e.g. `['PERSONAL_BANK']`.
  final List<String>? connectorTypes;

  /// Show only these connector ids.
  final List<int>? connectorIds;

  /// ISO-3166-1 alpha-2 country codes, e.g. `['BR']`.
  final List<String>? countries;

  /// ISO language code; the widget defaults to Portuguese.
  final String? language;

  /// Skip the picker and jump straight to this connector's login screen.
  final int? selectedConnectorId;

  /// Custom-scheme used for the Open Finance OAuth deep-link return
  /// (e.g. `"malvo"` for `malvo://oauth-callback`). When set, banks that refuse
  /// embedded WebViews are opened in the system browser and the flow resumes on
  /// the deep link. The same redirect URI must be passed to `POST /connect_token`
  /// as `options.oauthRedirectUri` and registered in the host app's manifest.
  final String? oauthRedirectScheme;

  /// Connection (or update) succeeded. Payload: `{ item: { id, status, ... } }`.
  final void Function(dynamic data)? onSuccess;

  /// Connection failed. Payload: `{ code, message, itemId? }`.
  final void Function(dynamic error)? onError;

  /// The widget finished its first load and is visible.
  final VoidCallback? onOpen;

  /// The user closed the widget (X button).
  final VoidCallback? onClose;

  /// Fine-grained lifecycle telemetry. Receives every bridged message plus
  /// `OPEN` / `SUCCESS` / `ERROR` / `CLOSE` mirrors.
  final void Function(dynamic payload)? onEvent;

  /// Optional widget shown while the page loads. Defaults to a centered spinner.
  final WidgetBuilder? loadingBuilder;

  @override
  State<MalvoConnect> createState() => _MalvoConnectState();
}

class _MalvoConnectState extends State<MalvoConnect> {
  late final WebViewController _controller;
  StreamSubscription<Uri>? _linkSub;
  bool _loading = true;
  bool _openReported = false;

  @override
  void initState() {
    super.initState();
    _setupController();
    _setupDeepLinks();
  }

  void _setupController() {
    final uri = buildConnectUri(
      baseUrl: widget.baseUrl,
      connectToken: widget.connectToken,
      includeSandbox: widget.includeSandbox,
      updateItem: widget.updateItem,
      connectorTypes: widget.connectorTypes,
      connectorIds: widget.connectorIds,
      countries: widget.countries,
      language: widget.language,
      selectedConnectorId: widget.selectedConnectorId,
    );

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel(
        _kChannelName,
        onMessageReceived: (JavaScriptMessage message) =>
            _handleBridgeMessage(message.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted && _loading) setState(() => _loading = false);
            _reportOpen();
          },
          onNavigationRequest: _handleNavigation,
        ),
      )
      ..loadRequest(uri);
  }

  void _setupDeepLinks() {
    final scheme = widget.oauthRedirectScheme;
    if (scheme == null || scheme.isEmpty) return;
    final appLinks = AppLinks();
    _linkSub = appLinks.uriLinkStream.listen((uri) {
      if (uri.scheme.toLowerCase() == scheme.toLowerCase()) {
        // Bank redirected back to our deep link after an external-browser
        // OAuth. The WebView is still alive with sessionStorage intact, so
        // re-loading /connect/finish triggers the hosted resume logic.
        _controller.loadRequest(buildFinishUri(widget.baseUrl));
      }
    });
  }

  /// Opens true external OAuth pages in the system browser (only when a deep
  /// link scheme is configured). Everything else — including the in-WebView
  /// Open Finance flow — stays inside the WebView.
  FutureOr<NavigationDecision> _handleNavigation(NavigationRequest request) {
    final scheme = widget.oauthRedirectScheme;
    if (scheme == null || scheme.isEmpty) {
      return NavigationDecision.navigate;
    }

    final target = Uri.tryParse(request.url);
    if (target == null) return NavigationDecision.navigate;

    // A direct hit on our own deep link inside the WebView — hand off to the
    // app_links stream and stop the WebView from trying to load it.
    if (target.scheme.toLowerCase() == scheme.toLowerCase()) {
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  void _handleBridgeMessage(String raw) {
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      return;
    }

    final type = data['type'];
    if (type is! String) return;

    // Mirror every message to onEvent for telemetry parity.
    widget.onEvent?.call(data);

    switch (type) {
      case MalvoMessageType.success:
        widget.onSuccess?.call({'item': data['item']});
        break;
      case MalvoMessageType.error:
        widget.onError?.call(
          data['error'] ?? {'code': 'UNKNOWN', 'message': 'Erro desconhecido'},
        );
        break;
      case MalvoMessageType.close:
        widget.onClose?.call();
        break;
      default:
        // oauth-return and any future event types only surface via onEvent.
        break;
    }
  }

  void _reportOpen() {
    if (_openReported) return;
    _openReported = true;
    widget.onOpen?.call();
    widget.onEvent?.call({'type': 'OPEN'});
  }

  /// Optionally launch a URL in the external browser (exposed for advanced
  /// hosts that intercept OAuth themselves).
  Future<void> launchExternal(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          widget.loadingBuilder?.call(context) ??
              const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
