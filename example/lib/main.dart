import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:xwrap_dart/xwrap_dart.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'xwrap_dart Example',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatefulWidget {
  const ExampleHomePage({super.key});

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  final XwrapPlugin _plugin = XwrapPlugin();
  final List<String> _logs = <String>[];

  StreamSubscription<XwrapEvent>? _eventSub;
  bool _initialized = false;
  int _requestId = 0;

  @override
  void dispose() {
    _eventSub?.cancel();
    unawaited(_plugin.dispose());
    super.dispose();
  }

  Future<void> _initialize() async {
    if (_initialized) {
      _addLog('Already initialized');
      return;
    }

    try {
      await _plugin.initialize();
      _eventSub = _plugin.events.listen((event) {
        _addLog('EVENT ${event.core}/${event.kind}: ${event.message}');
      });
      setState(() {
        _initialized = true;
      });
      _addLog('Plugin initialized');
    } catch (e) {
      _addLog('Initialize failed: $e');
    }
  }

  Future<void> _selectSingCore() async {
    await _runCommand(
      XwrapCommand.selectCore(
        id: _nextId(),
        core: XwrapCore.sing,
        mode: XwrapMode.embedded,
      ),
      label: 'core.select(sing)',
    );
  }

  Future<void> _importSingConfig() async {
    const sampleJson = '{"outbounds":[{"type":"direct","tag":"direct"}]}';
    await _runCommand(
      XwrapCommand.importConfig(
        id: _nextId(),
        core: XwrapCore.sing,
        format: 'json',
        contentBase64: base64Encode(utf8.encode(sampleJson)),
      ),
      label: 'config.import(sing)',
    );
  }

  Future<void> _start() async {
    await _runCommand(
      XwrapCommand.start(id: _nextId(), core: XwrapCore.sing),
      label: 'runtime.start',
    );
  }

  Future<void> _state() async {
    await _runCommand(
      XwrapCommand.state(id: _nextId(), core: XwrapCore.sing),
      label: 'runtime.state',
    );
  }

  Future<void> _stop() async {
    await _runCommand(
      XwrapCommand.stop(id: _nextId(), core: XwrapCore.sing),
      label: 'runtime.stop',
    );
  }

  Future<void> _runCommand(XwrapCommand command, {required String label}) async {
    if (!_initialized) {
      _addLog('Initialize first');
      return;
    }

    try {
      final response = await _plugin.execute(command);
      _addLog('$label OK: ${jsonEncode(response.raw)}');
    } catch (e) {
      _addLog('$label FAIL: $e');
    }
  }

  String _nextId() {
    _requestId += 1;
    return 'example-$_requestId';
  }

  void _addLog(String message) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toIso8601String()}  $message');
      if (_logs.length > 200) {
        _logs.removeRange(200, _logs.length);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('xwrap_dart Example')),
      body: Column(
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ElevatedButton(
                onPressed: _initialize,
                child: const Text('Initialize'),
              ),
              ElevatedButton(
                onPressed: _selectSingCore,
                child: const Text('Select sing'),
              ),
              ElevatedButton(
                onPressed: _importSingConfig,
                child: const Text('Import config'),
              ),
              ElevatedButton(
                onPressed: _start,
                child: const Text('Start'),
              ),
              ElevatedButton(
                onPressed: _state,
                child: const Text('State'),
              ),
              ElevatedButton(
                onPressed: _stop,
                child: const Text('Stop'),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Text(_logs[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
