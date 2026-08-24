import 'package:url_launcher/url_launcher.dart';

/// Payment initiation (Pix / ITP) helper.
///
/// The redirection payment journey is NOT rendered in the Connect WebView: the
/// payer authorizes on their own bank, which blocks embedding its authorization
/// page. Open the payment initiation's [authorizationUrl] in the system browser
/// instead.
///
/// Create the initiation on your backend (`createPaymentInitiation` in
/// `@malvo/server`), then hand its `authorizationUrl` here:
///
/// ```dart
/// await openPaymentAuthorization(authorizationUrl);
/// ```
///
/// Returns whether the URL was launched.
Future<bool> openPaymentAuthorization(String authorizationUrl) {
  if (authorizationUrl.isEmpty) {
    throw ArgumentError('authorizationUrl is required');
  }
  return launchUrl(
    Uri.parse(authorizationUrl),
    mode: LaunchMode.externalApplication,
  );
}
