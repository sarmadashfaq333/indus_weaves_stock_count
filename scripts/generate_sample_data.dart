import 'dart:convert';
import 'dart:math';

void main() {
  final random = Random(42);

  final locations = List.generate(8, (i) => {
    'id': 'LOC-${i + 1}',
    'name': 'Rack ${String.fromCharCode(65 + i)}-${i + 1}',
    'zone': i < 4 ? 'Zone A' : 'Zone B',
  });

  final yarnNames = [
    'Cotton Yarn 30s',
    'Polyester Yarn 150D',
    'Linen Blend 40s',
    'Viscose Yarn 32s',
    'Cotton Fabric Roll',
    'Denim Fabric Roll',
    'Silk Blend Fabric',
    'Wool Yarn 2/28',
  ];

  final items = List.generate(10, (i) {
    final isFabric = i % 3 == 0;
    return {
      'id': 'ITEM-${i + 1}',
      'sku': 'SKU-${1000 + i}',
      'name': yarnNames[i % yarnNames.length],
      'unit': isFabric ? 'meters' : 'kg',
    };
  });

  final sessions = List.generate(5, (i) {
    final location = locations[random.nextInt(locations.length)];
    final numLines = 3 + random.nextInt(4);
    final lines = List.generate(numLines, (j) {
      final item = items[random.nextInt(items.length)];
      return {
        'id': 'LINE-${i + 1}-${j + 1}',
        'itemId': item['id'],
        'countedQty': (random.nextInt(100) + 10).toDouble(),
        'systemQty': (random.nextInt(100) + 10).toDouble(),
        'syncStatus': 'pending',
        'conflictMarker': false,
      };
    });
    return {
      'id': 'SESSION-${i + 1}',
      'locationId': location['id'],
      'startedAt': DateTime.now().subtract(Duration(days: i)).toIso8601String(),
      'status': 'open',
      'syncStatus': 'pending',
      'conflictMarker': false,
      'lines': lines,
    };
  });

  final data = {
    'locations': locations,
    'items': items,
    'sessions': sessions,
  };

  print(const JsonEncoder.withIndent('  ').convert(data));
}