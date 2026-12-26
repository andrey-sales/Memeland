import 'api_request.dart';

class UserIdRequest extends ApiRequest<String> {
  const UserIdRequest(super.client);

  @override
  String decode(Map<String, dynamic> json) =>
      (json['data'] as Map<String, dynamic>)['random_id'] as String;
}
