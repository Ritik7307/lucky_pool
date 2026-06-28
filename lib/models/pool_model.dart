import 'package:hive/hive.dart';

part 'pool_model.g.dart';

@HiveType(typeId: 0)
class PoolModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double contributionAmount;

  @HiveField(3)
  int totalMonths;

  @HiveField(4)
  int startMonth;

  @HiveField(5)
  int startYear;

  @HiveField(6)
  int currentMonthIndex;

  @HiveField(7)
  bool isCompleted;

  PoolModel({
    required this.id,
    required this.name,
    required this.contributionAmount,
    required this.totalMonths,
    required this.startMonth,
    required this.startYear,
    this.currentMonthIndex = 0,
    this.isCompleted = false,
  });
}
