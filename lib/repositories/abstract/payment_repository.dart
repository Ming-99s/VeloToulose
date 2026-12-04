import 'package:velo_toulose/models/payment.dart';

/// Read-only for the app: payments are created when a ride starts/ends or a pass is bought.
abstract class PaymentRepository {
  Future<List<Payment>> getPaymentsByUser(String userId);
  Future<Payment?> getPaymentById(String paymentId);
}
