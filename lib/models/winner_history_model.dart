import 'package:hive/hive.dart';

part 'winner_history_model.g.dart';

@HiveType(typeId: 3)
class WinnerHistoryModel extends HiveObject {
  @HiveField(0)
  int monthIndex;

  @HiveField(1)
  String memberId;

  @HiveField(2)
  DateTime dateWon;

  @HiveField(3)
  double amountWon;

  @HiveField(4)
  String poolId;

  @HiveField(5)
  String? remark;

  WinnerHistoryModel({
    required this.monthIndex,
    required this.memberId,
    required this.dateWon,
    required this.amountWon,
    required this.poolId,
    this.remark,
  });
}
