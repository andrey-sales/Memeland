import '../models/gif.dart';
import 'api_request.dart';

class GifListRequest extends ApiRequest<List<Gif>> {
  const GifListRequest(super.client);

  @override
  List<Gif> decode(Map<String, dynamic> json) => [
    for (final item in json['data'] as List)
      ?Gif.fromJson(item as Map<String, dynamic>),
  ];
}
