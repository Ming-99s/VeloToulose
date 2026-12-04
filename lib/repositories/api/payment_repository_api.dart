import 'package:velo_toulose/core/network/api_client.dart';
import 'package:velo_toulose/dtos/payment_dto.dart';
import 'package:velo_toulose/models/payment.dart';
import 'package:velo_toulose/repositories/abstract/payment_repository.dart';

class PaymentRepositoryApi implements PaymentRepository {
  PaymentRepositoryApi(this._api);
  final ApiClient _api;

  Payment _payment(dynamic json) {
    final map = json as Map<String, dynamic>;
    return PaymentDto.fromJson(map[PaymentDto.paymentIdKey] as String, map);
  }

  @override
  Future<List<Payment>> getPaymentsByUser(String userId) async {
    final list = await _api.get('/payments') as List;
    return list.map(_payment).toList();
  }

  @override
  Future<Payment?> getPaymentById(String paymentId) async {
    try {
      return _payment(await _api.get('/payments/${Uri.encodeComponent(paymentId)}'));
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }
}
