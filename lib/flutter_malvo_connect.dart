/// Malvo Connect SDK for Flutter.
///
/// A drop-in WebView widget that links a user's bank accounts (Open Finance
/// Brasil) through the hosted Malvo Connect widget — the 1:1 equivalent of
/// `flutter_pluggy_connect`, talking to your own Malvo API.
library flutter_malvo_connect;

export 'src/malvo_connect.dart' show MalvoConnect;
export 'src/malvo_connect_event.dart'
    show MalvoItem, MalvoError, MalvoMessageType;
export 'src/malvo_connect_options.dart' show buildConnectUri, buildFinishUri;
