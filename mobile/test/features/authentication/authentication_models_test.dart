import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';

void main() {
  test('authentication API models use snake-case wire keys', () {
    const LoginRequestModel request = LoginRequestModel(
      identifier: 'collector@example.com',
      password: 'secret',
      deviceId: 'installation-1',
    );

    expect(request.toJson(), <String, Object?>{
      'identifier': 'collector@example.com',
      'password': 'secret',
      'device_id': 'installation-1',
    });
  });

  test('authentication response maps to domain session', () {
    final AuthenticationResponseModel response =
        AuthenticationResponseModel.fromJson(<String, Object?>{
          'user': <String, Object?>{
            'id': 'user-1',
            'display_name': 'Collector',
            'business_id': 'business-1',
            'roles': <String>['collector'],
          },
          'tokens': <String, Object?>{
            'access_token': 'access',
            'refresh_token': 'refresh',
            'access_token_expires_at': '2026-07-24T11:00:00.000Z',
            'refresh_token_expires_at': '2026-08-24T11:00:00.000Z',
            'business_id': 'business-1',
          },
        });

    final session = response.toDomain();

    expect(session.user.displayName, 'Collector');
    expect(session.tokens.accessToken, 'access');
    expect(session.tokens.businessId, 'business-1');
  });
}
