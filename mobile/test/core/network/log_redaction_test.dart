import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/interceptors/log_redaction.dart';

void main() {
  group('LogRedaction', () {
    test('redacts known sensitive keys case-insensitively', () {
      final Object? redacted = LogRedaction.redact(<String, Object?>{
        'Authorization': 'Bearer abc123',
        'password': 'hunter2',
        'username': 'kumar',
      });

      expect(redacted, <String, Object?>{
        'Authorization': '<redacted>',
        'password': '<redacted>',
        'username': 'kumar',
      });
    });

    test('recurses into nested maps and lists', () {
      final Object? redacted = LogRedaction.redact(<String, Object?>{
        'data': <String, Object?>{
          'user': <String, Object?>{'token': 'secret-token', 'id': 'u1'},
        },
        'items': <Object?>[
          <String, Object?>{'mpin': '1234'},
        ],
      });

      expect(
        redacted,
        <String, Object?>{
          'data': <String, Object?>{
            'user': <String, Object?>{'token': '<redacted>', 'id': 'u1'},
          },
          'items': <Object?>[
            <String, Object?>{'mpin': '<redacted>'},
          ],
        },
      );
    });

    test('describeBody returns a placeholder for null bodies', () {
      expect(LogRedaction.describeBody(null), '<empty>');
    });

    test('describeBody redacts and truncates very large bodies', () {
      final String longValue = 'x' * 5000;
      final String rendered = LogRedaction.describeBody(<String, Object?>{
        'password': 'hunter2',
        'note': longValue,
      });

      expect(rendered, isNot(contains('hunter2')));
      expect(rendered, contains('truncated'));
      expect(rendered.length, lessThan(longValue.length));
    });
  });
}
