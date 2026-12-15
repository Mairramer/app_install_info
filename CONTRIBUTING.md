# Contributing to `app_install_info`

Contributions are welcome! Please follow the guidelines below before opening a pull request:

1. **Format all Dart code** (page width 100, configured in `analysis_options.yaml`):
   ```bash
   dart format .
   ```
2. **Pass static analysis and tests**:
   ```bash
   flutter analyze
   flutter test
   (cd example && flutter test)
   ```
3. **Regenerate Pigeon bindings** whenever `pigeons/app_install_info.dart` changes:
   ```bash
   dart run pigeon --input pigeons/app_install_info.dart
   ```
4. **Update `CHANGELOG.md`** and `pubspec.yaml` for user-facing changes.
5. **Verify publishing**:
   ```bash
   dart pub publish --dry-run
   ```

