import 'dart:convert';

enum XwrapCore { xray, sing }

enum XwrapMode { embedded, external }

extension XwrapCoreValue on XwrapCore {
  String get value => this == XwrapCore.xray ? 'xray' : 'sing';
}

extension XwrapModeValue on XwrapMode {
  String get value => this == XwrapMode.embedded ? 'embedded' : 'external';
}

class XwrapCommand {
  XwrapCommand({
    required this.id,
    required this.op,
    this.core,
    Map<String, dynamic>? params,
  }) : params = params ?? const <String, dynamic>{};

  final String id;
  final String op;
  final String? core;
  final Map<String, dynamic> params;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'op': op,
      'params': params,
    };
    if (core != null && core!.isNotEmpty) {
      map['core'] = core;
    }
    return map;
  }

  String toJsonText() => jsonEncode(toJson());

  factory XwrapCommand.selectCore({
    required String id,
    required XwrapCore core,
    XwrapMode mode = XwrapMode.embedded,
    String? binaryPath,
    List<String>? env,
    String? workDir,
    int? stopTimeoutMs,
    int? startTimeoutMs,
    bool autoRestart = false,
  }) {
    return XwrapCommand(
      id: id,
      op: 'core.select',
      params: <String, dynamic>{
        'core': core.value,
        'mode': mode.value,
        if (binaryPath != null && binaryPath.isNotEmpty) 'binaryPath': binaryPath,
        if (env != null && env.isNotEmpty) 'env': env,
        if (workDir != null && workDir.isNotEmpty) 'workDir': workDir,
        if (stopTimeoutMs != null) 'stopTimeoutMs': stopTimeoutMs,
        if (startTimeoutMs != null) 'startTimeoutMs': startTimeoutMs,
        'autoRestart': autoRestart,
      },
    );
  }

  factory XwrapCommand.importConfig({
    required String id,
    required XwrapCore core,
    required String format,
    required String contentBase64,
  }) {
    return XwrapCommand(
      id: id,
      op: 'config.import',
      core: core.value,
      params: <String, dynamic>{
        'format': format,
        'contentBase64': contentBase64,
      },
    );
  }

  factory XwrapCommand.exportConfig({
    required String id,
    required XwrapCore core,
  }) {
    return XwrapCommand(id: id, op: 'config.export', core: core.value);
  }

  factory XwrapCommand.start({required String id, required XwrapCore core}) {
    return XwrapCommand(id: id, op: 'runtime.start', core: core.value);
  }

  factory XwrapCommand.stop({required String id, required XwrapCore core}) {
    return XwrapCommand(id: id, op: 'runtime.stop', core: core.value);
  }

  factory XwrapCommand.restart({required String id, required XwrapCore core}) {
    return XwrapCommand(id: id, op: 'runtime.restart', core: core.value);
  }

  factory XwrapCommand.kill({required String id, required XwrapCore core}) {
    return XwrapCommand(id: id, op: 'runtime.kill', core: core.value);
  }

  factory XwrapCommand.state({required String id, required XwrapCore core}) {
    return XwrapCommand(id: id, op: 'runtime.state', core: core.value);
  }
}

class XwrapResponse {
  XwrapResponse({
    required this.op,
    required this.success,
    required this.raw,
    this.error,
    this.data,
    this.taskId,
    this.requestId,
    this.result,
  });

  final String op;
  final bool success;
  final String? error;
  final dynamic data;
  final int? taskId;
  final String? requestId;
  final dynamic result;
  final Map<String, dynamic> raw;

  factory XwrapResponse.fromEnvelope(Map<String, dynamic> envelope) {
    final data = envelope['data'];
    int? parsedTaskId;
    String? parsedRequestId;
    dynamic parsedResult;

    if (data is Map<String, dynamic>) {
      final taskValue = data['taskId'];
      if (taskValue is int) {
        parsedTaskId = taskValue;
      } else if (taskValue is num) {
        parsedTaskId = taskValue.toInt();
      }

      final requestValue = data['id'];
      if (requestValue is String && requestValue.isNotEmpty) {
        parsedRequestId = requestValue;
      }
      parsedResult = data['result'];
    }

    return XwrapResponse(
      op: envelope['op']?.toString() ?? 'unknown',
      success: envelope['success'] == true,
      error: envelope['error']?.toString(),
      data: data,
      taskId: parsedTaskId,
      requestId: parsedRequestId,
      result: parsedResult,
      raw: envelope,
    );
  }
}

class XwrapEvent {
  XwrapEvent({
    required this.core,
    required this.kind,
    required this.message,
    required this.raw,
    this.time,
    this.error,
    this.data,
  });

  final String core;
  final String kind;
  final String message;
  final String? time;
  final String? error;
  final dynamic data;
  final Map<String, dynamic> raw;

  factory XwrapEvent.fromEnvelope(Map<String, dynamic> envelope) {
    final data = envelope['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('event envelope missing data map');
    }
    final event = data['event'];
    if (event is! Map<String, dynamic>) {
      throw const FormatException('event envelope missing event payload');
    }

    return XwrapEvent(
      core: data['core']?.toString() ?? 'unknown',
      kind: event['kind']?.toString() ?? 'unknown',
      message: event['message']?.toString() ?? '',
      time: event['time']?.toString(),
      error: event['error']?.toString(),
      data: event['data'],
      raw: envelope,
    );
  }
}
