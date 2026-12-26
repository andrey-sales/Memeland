import 'api_function.dart';

class SearchFunction extends ApiFunction {
  const SearchFunction({
    required this.query,
    required this.offset,
    required this.limit,
    this.userId = '',
  });

  final String query;
  final int offset;
  final int limit;
  final String userId;

  @override
  String get path => 'gifs/search';

  @override
  Map<String, String> get parameters => {
    'q': query,
    'offset': '$offset',
    'limit': '$limit',
    'lang': 'pt',
    if (userId.isNotEmpty) 'random_id': userId,
  };
}
