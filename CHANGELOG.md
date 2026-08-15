## 0.2.0

- Add `openPaymentAuthorization(authorizationUrl)` — open a Pix payment
  initiation's authorization page in the system browser. The redirection payment
  journey is not rendered in the Connect WebView (banks block embedding). Pair it
  with `createPaymentInitiation` in `@malvo/server`.

## 0.1.0

- Initial release.
- `MalvoConnect` widget: loads the hosted Malvo Connect widget in a WebView and
  bridges `malvo:success` / `malvo:error` / `malvo:close` events to
  `onSuccess` / `onError` / `onClose` / `onEvent` callbacks.
- Open Finance OAuth runs inside the WebView by default, with optional
  external-browser + deep-link return via `oauthRedirectScheme` (`app_links`).
