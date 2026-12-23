/// What to change before the first run, besides putting `pinvault_security.json`
/// (from your panel) into `android/app/src/main/assets/` and `ios/Runner/`.
abstract final class SampleConfig {
  /// Copy "id" and "url" from the security file: they must be the same.
  static const configApiId = 'default-tls';
  static const configApiUrl = 'https://YOUR-SERVER.pinvaultcloud.com:7101/';

  /// An address you pinned in the panel (Protected addresses).
  static const requestUrl = 'https://api.example.com/';

  /// Optional: the name of a vault file the security file declares.
  /// Empty hides the vault part of the screen.
  static const vaultFile = '';
}
