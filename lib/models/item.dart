import 'package:hive/hive.dart';

part 'item.g.dart';

@HiveType(typeId: 1)
class Item extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String sku;
  @HiveField(2)
  final String name;
  @HiveField(3)
  final String unit;

  Item({required this.id, required this.sku, required this.name, required this.unit});
}