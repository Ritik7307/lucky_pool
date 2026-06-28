import 'package:hive/hive.dart';

part 'member_model.g.dart';

@HiveType(typeId: 1)
class MemberModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? phoneNumber;

  @HiveField(3)
  String? photoPath;

  @HiveField(4)
  bool hasWon;

  @HiveField(5)
  String poolId;

  MemberModel({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.photoPath,
    this.hasWon = false,
    required this.poolId,
  });
}
