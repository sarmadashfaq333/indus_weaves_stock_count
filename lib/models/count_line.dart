import 'package:hive/hive.dart';

part 'count_line.g.dart';

@HiveType(typeId: 2)
class CountLine extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String sessionId;
  @HiveField(2)
  final String itemId;
  @HiveField(3)
  double countedQty;
  @HiveField(4)
  double? systemQty;
  @HiveField(5)
  String syncStatus;
  @HiveField(6)
  bool conflictMarker;
  @HiveField(7)
  DateTime updatedAt;

  CountLine({
    required this.id,
    required this.sessionId,
    required this.itemId,
    required this.countedQty,
    this.systemQty,
    this.syncStatus = 'pending',
    this.conflictMarker = false,
    required this.updatedAt,
  });
}