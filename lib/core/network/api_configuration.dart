import 'package:flutter/foundation.dart';

/// Compile-time configuration for the optional Azmoon Saz API connection.
///
/// Leave `API_BASE_URL` undefined to retain the app's local-only workflow.
/// A release build accepts HTTPS endpoints only.
final class ApiConfiguration {
  const ApiConfiguration._(this.baseUri);

  /// Creates the configuration from `--dart-define=API_BASE_URL=...`.
  factory ApiConfiguration.fromEnvironment() {
    const rawUrl = String.fromEnvironment('API_BASE_URL');
    if (rawUrl.isEmpty) return const ApiConfiguration._(null);
    return ApiConfiguration.parse(rawUrl);
  }

  factory ApiConfiguration.parse(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      throw ArgumentError.value(
        rawUrl,
        'API_BASE_URL',
        'must be an absolute HTTP or HTTPS origin without credentials, '
            'a query, or a fragment.',
      );
    }
    if (kReleaseMode && uri.scheme != 'https') {
      throw ArgumentError.value(
        rawUrl,
        'API_BASE_URL',
        'must use HTTPS in a release build.',
      );
    }
    return ApiConfiguration._(
      uri.replace(path: uri.path.replaceFirst(RegExp(r'/$'), '')),
    );
  }

  final Uri? baseUri;

  bool get isRemoteEnabled => baseUri != null;

  Uri get requiredBaseUri {
    final configuredUri = baseUri;
    if (configuredUri == null) {
      throw StateError('API_BASE_URL is not configured.');
    }
    return configuredUri;
  }
}
