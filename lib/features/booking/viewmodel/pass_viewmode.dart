import 'package:flutter/material.dart';
import 'package:velo_toulose/core/enum/pass_plans.dart';
import 'package:velo_toulose/models/pass.dart';
import 'package:velo_toulose/repositories/abstract/pass_repository.dart';

class PassViewModel extends ChangeNotifier {
  final PassRepository passRepository;

  PassViewModel({required this.passRepository}) {
    loadPlans();
  }

  List<PassPlan> plans = [];
  bool isLoading = false;
  bool isPurchasing = false;
  String? error;

  int _selectedIndex = 2; // annual pass by default
  int get selectedIndex => _selectedIndex.clamp(0, plans.isEmpty ? 0 : plans.length - 1);
  PassPlan? get selectedPlan => plans.isEmpty ? null : plans[selectedIndex];

  Future<void> loadPlans() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      plans = await passRepository.fetchPlans();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectPass(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  /// Price, dates and the payment are decided by the server.
  /// Returns null and sets [error] if the purchase failed.
  Future<Pass?> purchaseSelectedPass(String userId) async {
    final plan = selectedPlan;
    if (plan == null) return null;

    isPurchasing = true;
    error = null;
    notifyListeners();
    try {
      return await passRepository.purchasePass(userId: userId, type: plan.type);
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      isPurchasing = false;
      notifyListeners();
    }
  }
}
