import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/user_dto.dart';
import 'package:velo_toulose/models/user.dart';
import 'package:velo_toulose/repositories/abstract/user_repository.dart';

class UserRepositoryApi implements UserRepository {
  UserRepositoryApi(this._api);
  final ApiClient _api;

  User _user(dynamic json) {
    final map = json as Map<String, dynamic>;
    return UserDto.fromJson(map['userId'] as String, map);
  }

  Future<User> _authenticate(String path, Map<String, String> body) async {
    final res = await _api.post(path, body) as Map<String, dynamic>;
    await _api.setToken(res['token'] as String);
    return _user(res['user']);
  }

  @override
  Future<User> login(String email, String password) {
    return _authenticate('/auth/login', {'email': email, 'password': password});
  }

  @override
  Future<User> register(String firstName, String lastName, String email, String password) {
    return _authenticate('/auth/register', {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
    });
  }

  /// The server knows who is logged in from the token, so [id] is not sent.
  /// Returns null when there is no valid session.
  @override
  Future<User?> getUserById(String id) async {
    if (!await _api.hasToken) return null;
    try {
      return _user(await _api.get('/users/me'));
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.isNotFound) {
        await _api.setToken(null); // expired or deleted: log out
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<void> updateUser(User user) async {
    await _api.patch('/users/me', {
      'firstName': user.firstName,
      'lastName': user.lastName,
    });
  }

  @override
  Future<void> logout() => _api.setToken(null);
}
