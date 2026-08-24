/// Malvo Connect SDK for Flutter.
///
/// A WebView widget that links a user's bank accounts (Open Finance
/// Brasil) through the hosted Malvo Connect widget, talking to your own Malvo
/// API.
library flutter_malvo_connect;

export 'src/malvo_connect.dart' show MalvoConnect;
export 'src/malvo_connect_event.dart'
    show MalvoItem, MalvoError, MalvoMessageType;
export 'src/malvo_connect_options.dart' show buildConnectUri, buildFinishUri;
export 'src/malvo_payment.dart' show openPaymentAuthorization;
export 'src/malvo_fido.dart'
    show
        MalvoFidoAuthenticator,
        FidoOptions,
        FidoCredential,
        FidoAssertion;
