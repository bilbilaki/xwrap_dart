package com.esil.xwrap_dart

import io.flutter.embedding.engine.plugins.FlutterPlugin

class XwrapDartPlugin : FlutterPlugin {
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        // No MethodChannel needed. Dart FFI loads libxwrap.so directly.
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        // No-op.
    }
}
