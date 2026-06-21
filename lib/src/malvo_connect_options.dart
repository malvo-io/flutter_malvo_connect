/// Builds the hosted Connect Widget URL from the [MalvoConnect] options.
///
/// The hosted widget reads `token` and `resumeItemId` from the query today;
/// the filtering params (`includeSandbox`, `connectorTypes`, ...) are sent
/// forward-compatibly so they take effect as soon as the widget honours them.
library;

/// Assembles `"$baseUrl/connect?..."` for the given options.
///
/// [baseUrl] is normalized (trailing slashes stripped). When [resumeItemId] is
/// provided it is appended so the widget resumes a pending OAuth flow.
Uri buildConnectUri({
  required String baseUrl,
  required String connectToken,
  bool includeSandbox = false,
  String? updateItem,
  List<String>? connectorTypes,
  List<int>? connectorIds,
  List<String>? countries,
  String? language,
  int? selectedConnectorId,
  String? resumeItemId,
}) {
  final normalized = baseUrl.replaceAll(RegExp(r'/+$'), '');
  final params = <String, String>{'token': connectToken};

  if (resumeItemId != null && resumeItemId.isNotEmpty) {
    params['resumeItemId'] = resumeItemId;
  }
  if (includeSandbox) {
    params['includeSandbox'] = 'true';
  }
  if (updateItem != null && updateItem.isNotEmpty) {
    params['updateItem'] = updateItem;
  }
  if (connectorTypes != null && connectorTypes.isNotEmpty) {
    params['connectorTypes'] = connectorTypes.join(',');
  }
  if (connectorIds != null && connectorIds.isNotEmpty) {
    params['connectorIds'] = connectorIds.join(',');
  }
  if (countries != null && countries.isNotEmpty) {
    params['countries'] = countries.join(',');
  }
  if (language != null && language.isNotEmpty) {
    params['language'] = language;
  }
  if (selectedConnectorId != null) {
    params['selectedConnectorId'] = selectedConnectorId.toString();
  }

  return Uri.parse('$normalized/connect').replace(queryParameters: params);
}

/// The hosted OAuth-return landing page (`/connect/finish`). Re-loaded inside
/// the WebView after an external-browser OAuth redirect so the widget's
/// sessionStorage-based resume kicks in.
Uri buildFinishUri(String baseUrl) {
  final normalized = baseUrl.replaceAll(RegExp(r'/+$'), '');
  return Uri.parse('$normalized/connect/finish');
}
