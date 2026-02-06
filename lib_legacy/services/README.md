# Recorder and audio services

This folder contains the mock `RecorderService` used for fast development and
an example `recorder_real.dart` showing how to enable real recording with the
`record` plugin.

Quick switch guide

- Keep `useRealRecorder = false` in `lib/services/recorder.dart` while
  developing or running in environments where native plugins may fail.
- To enable real recording later:
  1. Add `record` to `pubspec.yaml` and run `flutter pub get`.
  2. Set `useRealRecorder = true` in `recorder.dart` and import or copy the
     implementation from `recorder_real.dart`.
  3. Test on a physical device and resolve any plugin-specific build issues.
