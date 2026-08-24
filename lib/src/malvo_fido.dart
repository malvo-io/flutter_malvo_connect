/// WebAuthn registration options / sign options, exchanged verbatim with the
/// Malvo backend during the JSR journey.
typedef FidoOptions = Map<String, dynamic>;

/// Credential produced by the registration ceremony.
typedef FidoCredential = Map<String, dynamic>;

/// Assertion produced by the sign ceremony.
typedef FidoAssertion = Map<String, dynamic>;

/// No-redirection (JSR / FIDO) payment journey — extension point.
///
/// In the JSR journey the payer authorizes the Pix on-device with biometrics
/// (WebAuthn/passkey), in two ceremonies: registering a credential once, then
/// signing each payment. This SDK does **not** bundle a passkey plugin — you
/// keep control of the authenticator (e.g. the `passkeys` package) and of the
/// associated-domains / assetlinks configuration for the Malvo/Celcoin relying
/// party.
///
/// Typical flow (backend steps run on your server via `@malvo/server`):
///
/// 1. `createEnrollment` -> `fidoRegistrationOptions(enrollmentId)`
/// 2. `authenticator.createCredential(options)` -> `fidoRegistration(...)`
/// 3. `createEnrollmentPaymentInitiation(...)` -> `fidoSignOptions(paymentId)`
/// 4. `authenticator.getAssertion(options)` -> `authoriseFido(...)`
/// 5. `executePixV4(...)`
abstract class MalvoFidoAuthenticator {
  /// Run the WebAuthn registration ceremony for [options] and return the credential.
  Future<FidoCredential> createCredential(FidoOptions options);

  /// Run the WebAuthn assertion ceremony for [options] and return the assertion.
  Future<FidoAssertion> getAssertion(FidoOptions options);
}
