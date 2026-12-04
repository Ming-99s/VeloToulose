import 'package:velo_toulose/core/enum/pass_plans.dart';
import 'package:velo_toulose/core/enum/pass_type.dart';
import 'package:velo_toulose/models/pass.dart';

abstract class PassRepository {
  /// Plans to show on the pass selection screen (prices come from the server).
  Future<List<PassPlan>> fetchPlans();
  Future<Pass?> getPassById(String id);
  Future<Pass?> getPassForUser(String userId);

  /// Buys a pass. The server sets the price and dates and records the payment.
  Future<Pass> purchasePass({required String userId, required PassType type});
}
