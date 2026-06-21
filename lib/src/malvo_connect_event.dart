/// Typed views over the JSON messages the hosted Malvo Connect widget posts
/// across the WebView bridge (`window.MalvoConnect.postMessage`).
///
/// The raw wire shapes mirror `frontend/public/widget.js`:
///   { "type": "malvo:success", "item": { ... } }
///   { "type": "malvo:error",   "error": { "code", "message", "itemId"? } }
///   { "type": "malvo:close" }
///   { "type": "malvo:oauth-return", "itemId": "...", "status": "SUCCESS" }
///
/// Callbacks still receive the decoded `Map` (`dynamic`) for parity with
/// `flutter_pluggy_connect`; these models are convenience wrappers on top.
library;

/// Wire message types emitted by the hosted widget.
class MalvoMessageType {
  const MalvoMessageType._();

  static const String success = 'malvo:success';
  static const String error = 'malvo:error';
  static const String close = 'malvo:close';
  static const String oauthReturn = 'malvo:oauth-return';
}

/// A successfully created/updated Item, as surfaced to `onSuccess`.
///
/// Only a thin set of fields is guaranteed by the Connect Token plane
/// (`id`, `status`, `connector`); the full decoded map is kept in [raw].
class MalvoItem {
  const MalvoItem({
    required this.id,
    required this.status,
    required this.connector,
    required this.raw,
  });

  /// Item UUID.
  final String id;

  /// Item status, e.g. `UPDATED`, `LOGIN_ERROR`, `OUTDATED`.
  final String? status;

  /// Decoded connector object (`{ id, name, imageUrl, ... }`).
  final Map<String, dynamic>? connector;

  /// The full decoded item map exactly as received over the bridge.
  final Map<String, dynamic> raw;

  static MalvoItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    final id = map['id'];
    if (id is! String) return null;
    final connector = map['connector'];
    return MalvoItem(
      id: id,
      status: map['status'] as String?,
      connector: connector is Map ? Map<String, dynamic>.from(connector) : null,
      raw: map,
    );
  }

  @override
  String toString() => 'MalvoItem(id: $id, status: $status)';
}

/// An error surfaced to `onError`.
///
/// [code] includes item error codes (`INVALID_CREDENTIALS`,
/// `INVALID_CREDENTIALS_MFA`, `ALREADY_LOGGED_IN`, `ACCOUNT_LOCKED`,
/// `ACCOUNT_NEEDS_ACTION`, `SITE_NOT_AVAILABLE`, `USER_INPUT_TIMEOUT`,
/// `USER_AUTHORIZATION_PENDING`, `USER_NOT_SUPPORTED`, `CONNECTOR_DISABLED`,
/// `CONNECTION_ERROR`) plus widget-specific `UNAUTHORIZED` and `TOKEN_EXPIRED`.
class MalvoError {
  const MalvoError({
    required this.code,
    required this.message,
    this.itemId,
    required this.raw,
  });

  final String code;
  final String message;
  final String? itemId;
  final Map<String, dynamic> raw;

  static MalvoError fromJson(Object? json) {
    if (json is! Map) {
      return const MalvoError(
        code: 'UNKNOWN',
        message: 'Erro desconhecido',
        raw: {},
      );
    }
    final map = Map<String, dynamic>.from(json);
    return MalvoError(
      code: (map['code'] as String?) ?? 'UNKNOWN',
      message: (map['message'] as String?) ?? 'Erro desconhecido',
      itemId: map['itemId'] as String?,
      raw: map,
    );
  }

  @override
  String toString() => 'MalvoError(code: $code, message: $message)';
}
