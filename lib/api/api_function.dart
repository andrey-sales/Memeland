const giphyApiKey = String.fromEnvironment('GIPHY_API_KEY');

abstract class ApiFunction {
  const ApiFunction();

  String get path;

  Map<String, String> get parameters => const {};

  Uri get uri => Uri.https('api.giphy.com', '/v1/$path', {
    'api_key': giphyApiKey,
    ...parameters,
  });
}
