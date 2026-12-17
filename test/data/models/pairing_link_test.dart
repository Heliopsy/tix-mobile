// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/models/pairing_link.dart';

Matcher _refused(TixErrorKind kind) =>
    throwsA(isA<TixException>().having((e) => e.kind, 'kind', kind));

String _link({
  String v = '1',
  String server = 'https://tix.example',
  String tenant = 'acme',
  String code = 'K7QX-93PD',
}) => Uri(
  scheme: 'tix',
  host: 'pair',
  queryParameters: {'v': v, 'server': server, 'tenant': tenant, 'code': code},
).toString();

void main() {
  group('PairingLink.read', () {
    test('reads the server, tenant and code', () {
      final link = PairingLink.read(_link());
      expect(link.baseUrl, 'https://tix.example');
      expect(link.tenant, 'acme');
      expect(link.code, 'K7QX-93PD');
      expect(link.plainHttp, isFalse);
      expect(link.host, 'tix.example');
    });

    test('spells the server as the connect screen does', () {
      final link = PairingLink.read(
        _link(server: 'https://tix.example:8443/tix/api/v1/'),
      );
      expect(link.baseUrl, 'https://tix.example:8443/tix');
      expect(link.host, 'tix.example:8443');
    });

    test('a bare host gets https', () {
      expect(
        PairingLink.read(_link(server: 'tix.example')).baseUrl,
        'https://tix.example',
      );
    });

    test('plain http is accepted and flagged', () {
      final link = PairingLink.read(_link(server: 'http://10.0.0.5:8080'));
      expect(link.baseUrl, 'http://10.0.0.5:8080');
      expect(link.plainHttp, isTrue);
    });

    test('surrounding whitespace from a paste is ignored', () {
      expect(PairingLink.read('  ${_link()}\n').tenant, 'acme');
    });

    test('a newer version asks for a newer app', () {
      expect(
        () => PairingLink.read(_link(v: '2')),
        _refused(TixErrorKind.pairingVersion),
      );
    });

    for (final v in ['', '0', '-1', 'one', '1.0']) {
      test('version "$v" is not a pairing link', () {
        expect(
          () => PairingLink.read(_link(v: v)),
          _refused(TixErrorKind.badPairingLink),
        );
      });
    }

    for (final server in [
      'ftp://tix.example',
      'javascript:alert(1)',
      '',
      'https://',
      ' https://tix.example',
    ]) {
      test('server "$server" is refused', () {
        expect(
          () => PairingLink.read(_link(server: server)),
          _refused(TixErrorKind.badPairingLink),
        );
      });
    }

    test('a missing tenant or code is refused', () {
      expect(
        () => PairingLink.read(_link(tenant: '')),
        _refused(TixErrorKind.badPairingLink),
      );
      expect(
        () => PairingLink.read(_link(code: '')),
        _refused(TixErrorKind.badPairingLink),
      );
      expect(
        () => PairingLink.read(_link(code: 'two words')),
        _refused(TixErrorKind.badPairingLink),
      );
    });

    for (final text in [
      'hello there',
      'https://tix.example/invite/tix_inv_abc',
      'https://tix.example/pair?v=1&tenant=acme&code=x',
      'tix://inbox',
      'tix://pairing?v=1',
      '%%%',
      '',
    ]) {
      test('"$text" is not a pairing link', () {
        expect(
          () => PairingLink.read(text),
          _refused(TixErrorKind.badPairingLink),
        );
      });
    }

    test('the code stays out of its string form', () {
      expect(PairingLink.read(_link()).toString(), isNot(contains('K7QX')));
    });
  });

  group('isPairingLink', () {
    test('knows a pairing link of any version or shape', () {
      expect(isPairingLink(Uri.parse('tix://pair?v=9')), isTrue);
      expect(isPairingLink(Uri.parse('TIX://PAIR')), isTrue);
    });

    test('leaves other links alone', () {
      expect(isPairingLink(Uri.parse('tix://inbox')), isFalse);
      expect(isPairingLink(Uri.parse('https://pair/x')), isFalse);
    });
  });
}
