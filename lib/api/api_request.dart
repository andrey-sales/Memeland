import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_function.dart';

abstract class ApiRequest<T> {
  const ApiRequest(this.client);

  final http.Client client;

  Future<T> send(ApiFunction function) async {
    final response = await client
        .get(function.uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}');
    }
    return decode(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  T decode(Map<String, dynamic> json);
}
