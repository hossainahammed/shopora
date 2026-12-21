import 'dart:convert';

import 'package:flutter/foundation.dart';

class ApiLogger {
  ApiLogger._();

  static const String _reset = '\x1B[0m';
  static const String _green = '\x1B[32m';
  static const String _red = '\x1B[31m';
  static const String _cyan = '\x1B[36m';
  static const int _maxBodyLength = 1400;

  static void logRequest({
    required String method,
    required Uri uri,
    Map<String, String>? headers,
  }) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('$_cyan┌── API REQUEST ──────────────────────────────────$_reset')
      ..writeln('$_cyan│ $method $uri$_reset');
    if (headers != null && headers.isNotEmpty) {
      buffer.writeln('$_cyan│ Headers: $headers$_reset');
    }
    buffer.write('$_cyan└─────────────────────────────────────────────────$_reset');
    debugPrint(buffer.toString());
  }

  static void logSuccess({
    required String method,
    required Uri uri,
    required int statusCode,
    required int elapsedMs,
    required String body,
  }) {
    if (!kDebugMode) return;
    final formattedBody = _formatBody(body);
    final buffer = StringBuffer()
      ..writeln('$_green┌── API RESPONSE [SUCCESS] ───────────────────────$_reset')
      ..writeln('$_green│ $method $uri$_reset')
      ..writeln('$_green│ Status: $statusCode OK  |  Time: ${elapsedMs}ms$_reset')
      ..writeln('$_green│ Body:$_reset');
    for (final line in formattedBody.split('\n')) {
      buffer.writeln('$_green│   $line$_reset');
    }
    buffer.write('$_green└─────────────────────────────────────────────────$_reset');
    debugPrint(buffer.toString());
  }

  static void logError({
    required String method,
    required Uri uri,
    int? statusCode,
    required int elapsedMs,
    required String error,
    String? body,
  }) {
    if (!kDebugMode) return;
    final statusLabel = statusCode != null ? 'HTTP $statusCode' : 'NETWORK/CLIENT';
    final buffer = StringBuffer()
      ..writeln('$_red┌── API RESPONSE [REJECTED / ERROR] ──────────────$_reset')
      ..writeln('$_red│ $method $uri$_reset')
      ..writeln('$_red│ Status: $statusLabel  |  Time: ${elapsedMs}ms$_reset')
      ..writeln('$_red│ Error : $error$_reset');
    if (body != null && body.trim().isNotEmpty) {
      final formattedBody = _formatBody(body);
      buffer.writeln('$_red│ Body:$_reset');
      for (final line in formattedBody.split('\n')) {
        buffer.writeln('$_red│   $line$_reset');
      }
    }
    buffer.write('$_red└─────────────────────────────────────────────────$_reset');
    debugPrint(buffer.toString());
  }

  static String _formatBody(String rawBody) {
    String output = rawBody;
    try {
      final decoded = jsonDecode(rawBody);
      output = const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
    }
    if (output.length > _maxBodyLength) {
      return '${output.substring(0, _maxBodyLength)}\n... [truncated ${output.length - _maxBodyLength} chars]';
    }
    return output;
  }
}
