import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

var logger = Logger(
  filter: DebugFilter(),
  printer: PrettyPrinter(methodCount: 0, excludeBox: {Level.info: true}),
  output: ConsoleOutput(),
);

class DebugFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    if (kDebugMode || event.level == Level.error || event.level == Level.warning) {
      return true;
    }
    return false;
  }
}

class ConsoleOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    if (kReleaseMode || !Platform.isIOS) {
      event.lines.forEach(debugPrint);
    } else {
      event.lines.forEach(developer.log);
    }
  }
}
