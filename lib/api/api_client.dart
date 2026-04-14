import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:requests_inspector/requests_inspector.dart';
import 'package:vroom/api/token_store.dart';

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStore? tokenStore,
  })  : _http = httpClient ?? http.Client(),
        _tokens = tokenStore ?? TokenStore();

  final http.Client _http;
  final TokenStore _tokens;

  Future<http.Response> get(Uri url) async {
    return _send(
      method: 'GET',
      url: url,
      send: () async => _http.get(url, headers: await _authHeaders()),
    );
  }

  Future<Map<String, String>> _authHeaders() async {
    final access = await _tokens.readAccessToken();
    if (access == null || access.isEmpty) return const {};
    return {'Authorization': 'Bearer $access'};
  }

  Future<http.Response> _send(
    {
      required String method,
      required Uri url,
      required Future<http.Response> Function() send,
      Map<String, String>? requestHeaders,
      Object? requestBody,
      String? requestName,
    }
  ) async {
    final res = await send();
    _logRequest(
      requestName: requestName ?? url.path,
      method: method,
      url: url,
      requestHeaders: requestHeaders,
      requestBody: requestBody,
      response: res,
    );
    return res;
  }

  void _logRequest({
    required String requestName,
    required String method,
    required Uri url,
    required http.Response response,
    Map<String, String>? requestHeaders,
    Object? requestBody,
  }) {
    RequestMethod rm;
    switch (method.toUpperCase()) {
      case 'POST':
        rm = RequestMethod.POST;
        break;
      case 'PUT':
        rm = RequestMethod.PUT;
        break;
      case 'PATCH':
        rm = RequestMethod.PATCH;
        break;
      case 'DELETE':
        rm = RequestMethod.DELETE;
        break;
      case 'GET':
      default:
        rm = RequestMethod.GET;
    }

    final responseBody = _tryJsonDecode(response.body) ?? response.body;
    final qp = url.queryParameters.isEmpty ? null : url.queryParameters;

    InspectorController().addNewRequest(
      RequestDetails(
        requestName: requestName,
        requestMethod: rm,
        url: url.toString(),
        headers: requestHeaders,
        requestBody: requestBody,
        queryParameters: qp,
        statusCode: response.statusCode,
        responseBody: responseBody,
      ),
    );
  }

  Object? _tryJsonDecode(String body) {
    final trimmed = body.trimLeft();
    if (trimmed.isEmpty) return null;
    final looksJson = trimmed.startsWith('{') || trimmed.startsWith('[');
    if (!looksJson) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
}

