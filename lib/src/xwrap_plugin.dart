import 'dart:async';
import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:isolate';

import 'package:ffi/ffi.dart';

import 'ffi_bindings.dart';
import 'models.dart';

typedef DynamicLibraryLoader = ffi.DynamicLibrary Function();

class XwrapPlugin {
  XwrapPlugin({DynamicLibraryLoader? dynamicLibraryLoader})
      : _dynamicLibraryLoader = dynamicLibraryLoader ?? _defaultLibraryLoader,
        _receivePort = ReceivePort();

  final DynamicLibraryLoader _dynamicLibraryLoader;
  final ReceivePort _receivePort;

  XwrapNativeBindings? _bindings;
  StreamSubscription<dynamic>? _portSubscription;

  final StreamController<XwrapEvent> _eventsController =
      StreamController<XwrapEvent>.broadcast();
  final Map<String, Completer<XwrapResponse>> _pendingByRequestId =
      <String, Completer<XwrapResponse>>{};
  final Map<int, Completer<XwrapResponse>> _pendingByTaskId =
      <int, Completer<XwrapResponse>>{};

  int _requestCounter = 0;
  bool _initialized = false;
  bool _disposed = false;

  Stream<XwrapEvent> get events => _eventsController.stream;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    if (_disposed) {
      throw StateError('XwrapPlugin has already been disposed');
    }

    final apiData = NativeApi.initializeApiDLData;
    if (apiData == null) {
      throw StateError('NativeApi.initializeApiDLData is null');
    }

    final bindings = XwrapNativeBindings(_dynamicLibraryLoader());
    bindings.bridgeInit(apiData);
    bindings.registerPort(_receivePort.sendPort.nativePort);
    _bindings = bindings;
    _portSubscription = _receivePort.listen(_handleNativeMessage);
    _initialized = true;
  }

  Future<XwrapResponse> execute(XwrapCommand command) {
    _ensureInitialized();

    final requestId = command.id.isEmpty ? _nextRequestId() : command.id;
    final completer = Completer<XwrapResponse>();
    _pendingByRequestId[requestId] = completer;

    final payload = XwrapCommand(
      id: requestId,
      op: command.op,
      core: command.core,
      params: command.params,
    ).toJsonText();

    final ptr = payload.toNativeUtf8();
    try {
      final taskId = _native.submitCommand(ptr, 0);
      if (taskId <= 0) {
        _pendingByRequestId.remove(requestId);
        throw StateError('native submit failed for op ${command.op}');
      }
      _pendingByTaskId[taskId] = completer;
    } finally {
      malloc.free(ptr);
    }

    return completer.future;
  }

  int submitRaw(Map<String, dynamic> request) {
    _ensureInitialized();
    final payload = jsonEncode(request);
    final ptr = payload.toNativeUtf8();
    try {
      return _native.submitCommand(ptr, 0);
    } finally {
      malloc.free(ptr);
    }
  }

  void cancelTask(int taskId) {
    _ensureInitialized();
    _native.stopTask(taskId, 0);
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }

    if (!_initialized) {
      await _eventsController.close();
      _disposed = true;
      return;
    }

    _native.unregisterPort();
    await _portSubscription?.cancel();
    _receivePort.close();

    final pending = <Completer<XwrapResponse>>{
      ..._pendingByRequestId.values,
      ..._pendingByTaskId.values,
    };
    _pendingByRequestId.clear();
    _pendingByTaskId.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('xwrap plugin disposed before response'));
      }
    }

    _initialized = false;
    _disposed = true;
    await _eventsController.close();
  }

  void _handleNativeMessage(dynamic message) {
    if (message is! String) {
      return;
    }
    if (message == 'registered' || message == 'unregistered') {
      return;
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(message);
    } catch (_) {
      return;
    }
    if (decoded is! Map<String, dynamic>) {
      return;
    }

    final op = decoded['op']?.toString();
    if (op == 'event') {
      try {
        _eventsController.add(XwrapEvent.fromEnvelope(decoded));
      } catch (_) {
        return;
      }
      return;
    }

    final response = XwrapResponse.fromEnvelope(decoded);
    _completePending(response);
  }

  void _completePending(XwrapResponse response) {
    Completer<XwrapResponse>? completer;

    if (response.requestId != null) {
      completer = _pendingByRequestId.remove(response.requestId);
    }

    if (completer == null && response.taskId != null) {
      completer = _pendingByTaskId.remove(response.taskId);
    }

    if (response.taskId != null) {
      _pendingByTaskId.remove(response.taskId);
    }
    if (response.requestId != null) {
      _pendingByRequestId.remove(response.requestId);
    }

    if (completer == null || completer.isCompleted) {
      return;
    }

    if (response.success) {
      completer.complete(response);
    } else {
      completer.completeError(
        StateError(response.error ?? 'xwrap command failed: ${response.op}'),
      );
    }
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('XwrapPlugin is not initialized');
    }
  }

  XwrapNativeBindings get _native {
    final bindings = _bindings;
    if (bindings == null) {
      throw StateError('Xwrap native bindings are not available');
    }
    return bindings;
  }

  String _nextRequestId() {
    _requestCounter++;
    return 'req-$_requestCounter';
  }

  static ffi.DynamicLibrary _defaultLibraryLoader() {
    return ffi.DynamicLibrary.open('libxwrap.so');
  }
}
