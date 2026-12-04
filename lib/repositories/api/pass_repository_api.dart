import 'package:velo_toulose/core/enum/pass_plans.dart';
import 'package:velo_toulose/core/enum/pass_type.dart';
import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/pass_dto.dart';
import 'package:velo_toulose/models/pass.dart';
import 'package:velo_toulose/repositories/abstract/pass_repository.dart';

class PassRepositoryApi implements PassRepository {
  PassRepositoryApi(this._api);
  final ApiClient _api;

  Pass _pass(dynamic json) {
    final map = json as Map<String, dynamic>;
    return PassDto.fromJson(map[PassDto.passIdKey] as String, map);
  }

  @override
  Future<List<PassPlan>> fetchPlans() async {
    final list = await _api.get('/passes/plans') as List;
    return list.map((json) => PassPlan.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<Pass?> getPassById(String id) async {
    try {
      return _pass(await _api.get('/passes/${Uri.encodeComponent(id)}'));
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// The user's currently valid pass. [userId] comes from the login token.
  @override
  Future<Pass?> getPassForUser(String userId) async {
    final json = await _api.get('/passes/me');
    return json == null ? null : _pass(json);
  }

  @override
  Future<Pass> purchasePass({required String userId, required PassType type}) async {
    final res = await _api.post('/passes', {'type': type.name}) as Map<String, dynamic>;
    return _pass(res['pass']);
  }
}
