## 0.1.0

- Initial release.
- `MalvoConnect` widget: loads the hosted Malvo Connect widget in a WebView and
  bridges `malvo:success` / `malvo:error` / `malvo:close` events to
  `onSuccess` / `onError` / `onClose` / `onEvent` callbacks.
- Open Finance OAuth runs inside the WebView by default, with optional
  external-browser + deep-link return via `oauthRedirectScheme` (`app_links`).
- API mirrors `flutter_pluggy_connect`.
