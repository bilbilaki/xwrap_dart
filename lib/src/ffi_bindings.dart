import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';

typedef _BridgeInitNative = ffi.Void Function(ffi.Pointer<ffi.Void>);
typedef _BridgeInitDart = void Function(ffi.Pointer<ffi.Void>);

typedef _RegisterPortNative = ffi.Void Function(ffi.Int64);
typedef _RegisterPortDart = void Function(int);

typedef _UnregisterPortNative = ffi.Void Function();
typedef _UnregisterPortDart = void Function();

typedef _SubmitCommandNative = ffi.Int64 Function(ffi.Pointer<Utf8>, ffi.Int64);
typedef _SubmitCommandDart = int Function(ffi.Pointer<Utf8>, int);

typedef _StopTaskNative = ffi.Void Function(ffi.Int64, ffi.Int64);
typedef _StopTaskDart = void Function(int, int);

class XwrapNativeBindings {
  XwrapNativeBindings(ffi.DynamicLibrary library)
      : _bridgeInit =
            library.lookupFunction<_BridgeInitNative, _BridgeInitDart>('BridgeInit'),
        _registerPort = library
            .lookupFunction<_RegisterPortNative, _RegisterPortDart>('RegisterPort'),
        _unregisterPort = library
            .lookupFunction<_UnregisterPortNative, _UnregisterPortDart>('UnregisterPort'),
        _submitCommand = library
            .lookupFunction<_SubmitCommandNative, _SubmitCommandDart>('SubmitCommand'),
        _stopTask = library.lookupFunction<_StopTaskNative, _StopTaskDart>('StopTask');

  final _BridgeInitDart _bridgeInit;
  final _RegisterPortDart _registerPort;
  final _UnregisterPortDart _unregisterPort;
  final _SubmitCommandDart _submitCommand;
  final _StopTaskDart _stopTask;

  void bridgeInit(ffi.Pointer<ffi.Void> api) => _bridgeInit(api);

  void registerPort(int port) => _registerPort(port);

  void unregisterPort() => _unregisterPort();

  int submitCommand(ffi.Pointer<Utf8> payload, int port) =>
      _submitCommand(payload, port);

  void stopTask(int taskId, int port) => _stopTask(taskId, port);
}
