import 'package:hive/hive.dart';
import 'count_line.dart';

part 'count_session.g.dart';

@HiveType(typeId: 3)
class CountSession extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String locationId;
  @HiveField(2)
  final DateTime startedAt;
  @HiveField(3)
  DateTime? completedAt;
  @HiveField(4)
  String status;
  @HiveField(5)
  String syncStatus;
  @HiveField(6)
  bool conflictMarker;
  @HiveField(7)
  List<CountLine> lines;

  CountSession({
    required this.id,
    required this.locationId,
    required this.startedAt,
    this.completedAt,
    this.status = 'open',
    this.syncStatus = 'pending',
    this.conflictMarker = false,
    List<CountLine>? lines,
  }) : lines = lines ?? [];
}