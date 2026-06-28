import 'package:hive/hive.dart';

part 'payment_model.g.dart';

@HiveType(typeId: 2)
class PaymentModel extends HiveObject {
  @HiveField(0)
  String memberId;

  @HiveField(1)
  int monthIndex;

  @HiveField(2)
  bool isPaid;

  @HiveField(3)
  String poolId;

  @HiveField(4)
  DateTime? paymentDate;

  PaymentModel({
    required this.memberId,
    required this.monthIndex,
    this.isPaid = false,
    required this.poolId,
    this.paymentDate,
  });
}
