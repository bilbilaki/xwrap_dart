# xwrap_dart

Flutter FFI plugin for `xwrap` native bridge (`libxwrap.so`).

## What this plugin provides

- Typed Dart API for xwrap bridge ops (`core.select`, `config.import`, `runtime.start`, etc.)
- Raw escape hatch (`submitRaw`) for direct JSON command dispatch
- Async runtime event stream from native side
- Android native auto-setup using prebuilt `../xwrap/dist/android/*/libxwrap.so`
- Auto-build fallback for missing ABIs via `make build-android-*`

## Android setup

Android builds are auto-wired. The plugin runs a `prepareXwrapNative` Gradle pre-build task that:
- reads `../xwrap/dist/android/<abi>/libxwrap.so`
- auto-builds missing ABIs in `../xwrap` with `make build-android-*`
- installs libs into plugin `jniLibs`

You can also run setup manually from this package root:

```bash
tool/setup_android_native.sh
```

This script:
- Uses existing libs from `../xwrap/dist/android/<abi>/libxwrap.so`
- Builds missing ABIs in `../xwrap` automatically
- Installs everything into `android/src/main/jniLibs/<abi>/libxwrap.so`

Verify:

```bash
tool/verify_android_native.sh
```

If your `xwrap` repo is elsewhere:

```bash
XWRAP_ROOT=/absolute/path/to/xwrap tool/setup_android_native.sh
```

For Gradle builds, set the same env var before `flutter build` if needed:

```bash
export XWRAP_ROOT=/absolute/path/to/xwrap
```

## Usage

```dart
import 'dart:convert';

import 'package:xwrap_dart/xwrap_dart.dart';

final plugin = XwrapPlugin();
await plugin.initialize();

plugin.events.listen((event) {
  // runtime lifecycle events
});

await plugin.execute(
  XwrapCommand.selectCore(
    id: '1',
    core: XwrapCore.xray,
    mode: XwrapMode.embedded,
  ),
);

await plugin.execute(
  XwrapCommand.importConfig(
    id: '2',
    core: XwrapCore.xray,
    format: 'protobuf',
    contentBase64: base64Encode([1, 2, 3]),
  ),
);

await plugin.execute(
  XwrapCommand.start(id: '3', core: XwrapCore.xray),
);

await plugin.dispose();
```

## Example app

A runnable Flutter usage example is available in `example/lib/main.dart`.

Run it with:

```bash
tool/setup_android_native.sh
cd example
flutter create . --platforms android
flutter pub get
flutter run
```

## Android manifest defaults

The plugin contributes a max-compatibility permission set:

- `INTERNET`
- `ACCESS_NETWORK_STATE`
- `ACCESS_WIFI_STATE`
- `CHANGE_NETWORK_STATE`
- `CHANGE_WIFI_STATE`
- `WAKE_LOCK`
- `FOREGROUND_SERVICE`
- `RECEIVE_BOOT_COMPLETED`
- `POST_NOTIFICATIONS`
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`

Host apps may still need app-specific runtime logic (foreground service notification channels, VPN service integration, OEM battery policy handling).
