# xwrap_dart example

## Run

From package root:

```bash
tool/setup_android_native.sh
cd example
flutter create . --platforms android
flutter pub get
flutter run
```

If `xwrap` is not located at `../xwrap`, set:

```bash
export XWRAP_ROOT=/absolute/path/to/xwrap
```

Then run the app and press buttons in order:
1. Initialize
2. Select sing
3. Import config
4. Start
5. State
6. Stop
