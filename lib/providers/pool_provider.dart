import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pool_model.dart';
import '../models/member_model.dart';
import '../models/payment_model.dart';
import '../models/winner_history_model.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';

class PoolProvider with ChangeNotifier {
  Box<PoolModel>? _poolBox;
  Box<MemberModel>? _memberBox;
  Box<PaymentModel>? _paymentBox;
  Box<WinnerHistoryModel>? _winnerBox;

  String? _selectedPoolId;

  List<PoolModel> get allPools => _poolBox?.values.toList() ?? [];

  PoolModel? get currentPool {
    if (_selectedPoolId == null || _poolBox == null) return null;
    try {
      return _poolBox!.values.firstWhere((p) => p.id == _selectedPoolId);
    } catch (e) {
      return null;
    }
  }

  void selectPool(String poolId) {
    _selectedPoolId = poolId;
    notifyListeners();
  }

  List<MemberModel> get members {
    if (_selectedPoolId == null) return [];
    return _memberBox?.values.where((m) => m.poolId == _selectedPoolId).toList() ?? [];
  }

  List<PaymentModel> get payments {
    if (_selectedPoolId == null) return [];
    return _paymentBox?.values.where((p) => p.poolId == _selectedPoolId).toList() ?? [];
  }

  List<WinnerHistoryModel> get winnerHistory {
    if (_selectedPoolId == null) return [];
    return _winnerBox?.values.where((w) => w.poolId == _selectedPoolId).toList() ?? [];
  }

  Future<void> init() async {
    _poolBox = await Hive.openBox<PoolModel>('poolBox');
    _memberBox = await Hive.openBox<MemberModel>('memberBox');
    _paymentBox = await Hive.openBox<PaymentModel>('paymentBox');
    _winnerBox = await Hive.openBox<WinnerHistoryModel>('winnerBox');
    notifyListeners();
  }

  Future<void> createPool({
    required String name,
    required double contributionAmount,
    required int totalMonths,
    required int startMonth,
    required int startYear,
  }) async {
    final pool = PoolModel(
      id: const Uuid().v4(),
      name: name,
      contributionAmount: contributionAmount,
      totalMonths: totalMonths,
      startMonth: startMonth,
      startYear: startYear,
      currentMonthIndex: 0,
      isCompleted: false,
    );
    await _poolBox?.add(pool);
    notifyListeners();
  }

  Future<void> addMember(String name, String? phone) async {
    if (_selectedPoolId == null) return;
    final member = MemberModel(id: const Uuid().v4(), name: name, phoneNumber: phone, poolId: _selectedPoolId!);
    await _memberBox?.add(member);
    notifyListeners();
  }
  
  Future<void> deleteMember(String memberId) async {
    final key = _memberBox?.keys.firstWhere((k) => _memberBox?.get(k)?.id == memberId, orElse: () => null);
    if (key != null) {
      await _memberBox?.delete(key);
      notifyListeners();
    }
  }

  bool isPaymentCompleteForMonth(int monthIndex) {
    if (members.isEmpty) return false;
    final paidCount = payments.where((p) => p.monthIndex == monthIndex && p.isPaid).length;
    return paidCount == members.length;
  }

  Future<void> togglePayment(String memberId, int monthIndex, bool isPaid, DateTime? date) async {
    if (_selectedPoolId == null) return;
    final existing = _paymentBox?.values.firstWhere(
      (p) => p.memberId == memberId && p.monthIndex == monthIndex && p.poolId == _selectedPoolId,
      orElse: () => PaymentModel(memberId: memberId, monthIndex: monthIndex, poolId: _selectedPoolId!),
    );
    
    if (existing != null && existing.isInBox) {
      existing.isPaid = isPaid;
      existing.paymentDate = date;
      await existing.save();
    } else {
      existing?.isPaid = isPaid;
      existing?.paymentDate = date;
      await _paymentBox?.add(existing!);
    }
    notifyListeners();
  }
  
  PaymentModel? getMemberPayment(String memberId, int monthIndex) {
    if (_selectedPoolId == null) return null;
    try {
      return _paymentBox?.values.firstWhere(
        (p) => p.memberId == memberId && p.monthIndex == monthIndex && p.poolId == _selectedPoolId
      );
    } catch (e) {
      return null;
    }
  }

  Future<MemberModel?> conductLuckyDraw({String? manualWinnerId, String? remark}) async {
    final pool = currentPool;
    if (pool == null) return null;

    final eligibleMembers = members.where((m) => !m.hasWon).toList();
    if (eligibleMembers.isEmpty && manualWinnerId == null) return null;

    MemberModel winner;
    if (manualWinnerId != null) {
      try {
        winner = members.firstWhere((m) => m.id == manualWinnerId);
      } catch (e) {
        return null; // Invalid manual winner
      }
    } else {
      final random = Random();
      final winnerIndex = random.nextInt(eligibleMembers.length);
      winner = eligibleMembers[winnerIndex];
    }

    winner.hasWon = true;
    await winner.save();

    final history = WinnerHistoryModel(
      monthIndex: pool.currentMonthIndex,
      memberId: winner.id,
      dateWon: DateTime.now(),
      amountWon: pool.contributionAmount * members.length,
      poolId: pool.id,
      remark: remark,
    );
    await _winnerBox?.add(history);

    pool.currentMonthIndex++;
    if (pool.currentMonthIndex >= pool.totalMonths) {
      pool.isCompleted = true;
    }
    await pool.save();

    notifyListeners();
    return winner;
  }

  Future<void> deletePool(String poolId) async {
    // Delete the pool itself
    final poolKey = _poolBox?.keys.firstWhere((k) => _poolBox?.get(k)?.id == poolId, orElse: () => null);
    if (poolKey != null) await _poolBox?.delete(poolKey);
    
    // Delete associated members
    final memberKeys = _memberBox?.keys.where((k) => _memberBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in memberKeys) {
      await _memberBox?.delete(k);
    }

    // Delete associated payments
    final paymentKeys = _paymentBox?.keys.where((k) => _paymentBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in paymentKeys) {
      await _paymentBox?.delete(k);
    }

    // Delete winner history
    final winnerKeys = _winnerBox?.keys.where((k) => _winnerBox?.get(k)?.poolId == poolId).toList() ?? [];
    for (var k in winnerKeys) {
      await _winnerBox?.delete(k);
    }

    if (_selectedPoolId == poolId) _selectedPoolId = null;
    notifyListeners();
  }
}