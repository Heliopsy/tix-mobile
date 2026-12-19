// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dio/dio.dart';

/// Asks the server to answer every request in the language [language]
/// names at the moment the request goes out, so a client built before the
/// reader switched language follows the switch.
class AcceptLanguageInterceptor extends Interceptor {
  /// Sends what [language] returns as `Accept-Language`; empty sends none.
  AcceptLanguageInterceptor(this.language);

  /// The language code to ask for, read once per request.
  final String Function() language;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final code = language();
    if (code.isNotEmpty) options.headers['Accept-Language'] = code;
    handler.next(options);
  }
}
