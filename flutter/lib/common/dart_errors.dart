import 'dart:io';

import 'package:flutter/foundation.dart';

/// Where a Dart exception goes in a release build.
///
/// Without this it goes nowhere. A widget whose `build` throws is replaced by
/// `ErrorWidget`, which in release renders as an empty grey box, so the whole
/// symptom is "the window is blank" -- and the Rust log, which is the only log
/// there is, stays clean because nothing on that side went wrong. A terminal
/// window that opened blank took an hour to narrow down for exactly this
/// reason.
///
/// Writes next to the Rust log so one directory holds both halves. The file is
/// separate rather than merged into the Rust log because this side has no FFI
/// call for logging and adding one would mean regenerating the bridge.
class DartErrors {
  static const _maxBytes = 512 * 1024;
  static File? _file;

  /// Installed once per isolate. Every window runs `main` in its own isolate,
  /// so each one installs its own -- which is what makes a sub-window's
  /// exception visible at all.
  static void install(String window) {
    _file = _open();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _write(window, details.exception, details.stack,
          context: details.context?.toString());
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _write(window, error, stack);
      return true;
    };
  }

  static File? _open() {
    try {
      final appData = Platform.environment['APPDATA'];
      final dir = appData == null || appData.isEmpty
          ? Directory.systemTemp.path
          : '$appData${Platform.pathSeparator}OpenUU${Platform.pathSeparator}log';
      Directory(dir).createSync(recursive: true);
      final file = File('$dir${Platform.pathSeparator}dart.log');
      // Truncate rather than rotate: this file matters while reproducing
      // something, and a half megabyte of it is already more than anyone reads.
      if (file.existsSync() && file.lengthSync() > _maxBytes) {
        file.writeAsStringSync('');
      }
      return file;
    } catch (_) {
      return null;
    }
  }

  static void _write(String window, Object error, StackTrace? stack,
      {String? context}) {
    final line = StringBuffer()
      ..write('[${DateTime.now().toIso8601String()}] window=$window ')
      ..write(context == null ? '' : 'while=$context ')
      ..writeln('error=$error');
    if (stack != null) {
      line.writeln(stack.toString().trimRight());
    }
    debugPrint(line.toString());
    try {
      _file?.writeAsStringSync(line.toString(), mode: FileMode.append);
    } catch (_) {
      // A log that cannot be written must not become a second failure on top
      // of the one it is reporting.
    }
  }
}
