import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:shopora/core/constants/api_constants.dart';
import 'package:shopora/core/error/exceptions.dart';
import 'package:shopora/core/network/api_logger.dart';

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String baseUrl = ApiConstants.baseUrl,
    Duration timeout = ApiConstants.requestTimeout,
    bool enableLogging = kDebugMode,
  })  : _client = httpClient ?? http.Client(),
        _baseUrl = baseUrl,
        _timeout = timeout,
        _enableLogging = enableLogging;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;
  final bool _enableLogging;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: queryParameters,
    );
    const headers = {'Accept': 'application/json'};
    final stopwatch = Stopwatch()..start();

    if (_enableLogging) {
      ApiLogger.logRequest(method: 'GET', uri: uri, headers: headers);
    }

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(_timeout);

      stopwatch.stop();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.trim().isEmpty) {
          if (_enableLogging) {
            ApiLogger.logError(
              method: 'GET',
              uri: uri,
              statusCode: response.statusCode,
              elapsedMs: stopwatch.elapsedMilliseconds,
              error: 'Received an empty response from server.',
            );
          }
          throw const ServerException('Received an empty response from server.');
        }

        if (_enableLogging) {
          ApiLogger.logSuccess(
            method: 'GET',
            uri: uri,
            statusCode: response.statusCode,
            elapsedMs: stopwatch.elapsedMilliseconds,
            body: response.body,
          );
        }
        return jsonDecode(response.body);
      }

      if (_enableLogging) {
        ApiLogger.logError(
          method: 'GET',
          uri: uri,
          statusCode: response.statusCode,
          elapsedMs: stopwatch.elapsedMilliseconds,
          error: 'Server rejected request with status ${response.statusCode}.',
          body: response.body,
        );
      }

      throw ServerException(
        'Server returned error (${response.statusCode}). Please try again.',
        response.statusCode,
      );
    } on SocketException catch (e) {
      stopwatch.stop();
      if (_enableLogging) {
        ApiLogger.logError(
          method: 'GET',
          uri: uri,
          elapsedMs: stopwatch.elapsedMilliseconds,
          error: 'No internet / SocketException: ${e.message}',
        );
      }
      throw const NoInternetException();
    } on TimeoutException {
      stopwatch.stop();
      if (_enableLogging) {
        ApiLogger.logError(
          method: 'GET',
          uri: uri,
          elapsedMs: stopwatch.elapsedMilliseconds,
          error: 'Request timed out after ${_timeout.inSeconds}s.',
        );
      }
      throw const RequestTimeoutException();
    } on http.ClientException catch (e) {
      stopwatch.stop();
      if (_enableLogging) {
        ApiLogger.logError(
          method: 'GET',
          uri: uri,
          elapsedMs: stopwatch.elapsedMilliseconds,
          error: 'HTTP ClientException: ${e.message}',
        );
      }
      final lower = e.message.toLowerCase();
      if (lower.contains('socket') ||
          lower.contains('failed host lookup') ||
          lower.contains('network is unreachable') ||
          lower.contains('connection refused') ||
          lower.contains('connection failed')) {
        throw const NoInternetException();
      }
      throw ServerException('Network error: ${e.message}');
    } on FormatException catch (e) {
      stopwatch.stop();
      if (_enableLogging) {
        ApiLogger.logError(
          method: 'GET',
          uri: uri,
          elapsedMs: stopwatch.elapsedMilliseconds,
          error: 'JSON FormatException: ${e.message}',
        );
      }
      throw const ServerException('Invalid data format received from server.');
    }
  }

  void close() {
    _client.close();
  }
}
