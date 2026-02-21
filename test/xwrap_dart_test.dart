import 'package:flutter_test/flutter_test.dart';
import 'package:xwrap_dart/xwrap_dart.dart';

void main() {
  test('serializes select core command', () {
    final command = XwrapCommand.selectCore(
      id: '1',
      core: XwrapCore.xray,
      mode: XwrapMode.embedded,
      autoRestart: true,
    );

    final map = command.toJson();
    expect(map['op'], 'core.select');
    expect(map['id'], '1');
    expect((map['params'] as Map<String, dynamic>)['core'], 'xray');
    expect((map['params'] as Map<String, dynamic>)['mode'], 'embedded');
    expect((map['params'] as Map<String, dynamic>)['autoRestart'], true);
  });

  test('parses success response envelope', () {
    final response = XwrapResponse.fromEnvelope({
      'op': 'runtime.state',
      'success': true,
      'data': {
        'taskId': 9,
        'id': 'req-9',
        'result': {'running': true}
      }
    });

    expect(response.success, true);
    expect(response.taskId, 9);
    expect(response.requestId, 'req-9');
    expect((response.result as Map<String, dynamic>)['running'], true);
  });

  test('parses event envelope', () {
    final event = XwrapEvent.fromEnvelope({
      'op': 'event',
      'success': true,
      'data': {
        'core': 'sing',
        'event': {
          'time': '2026-02-21T15:00:00Z',
          'kind': 'started',
          'message': 'runtime started',
          'error': '',
          'data': {'pid': 1234}
        }
      }
    });

    expect(event.core, 'sing');
    expect(event.kind, 'started');
    expect((event.data as Map<String, dynamic>)['pid'], 1234);
  });
}
