import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/location.dart';
import '../models/item.dart';
import '../models/count_session.dart';
import 'session_list_screen.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  @override
  void initState() {
    super.initState();
    _seedSampleDataIfEmpty();
  }

  Future<void> _seedSampleDataIfEmpty() async {
    final locBox = Hive.box<Location>('locations');
    final itemBox = Hive.box<Item>('items');

    if (locBox.isEmpty) {
      await locBox.addAll([
        Location(id: 'LOC-1', name: 'Rack A-1', zone: 'Zone A'),
        Location(id: 'LOC-2', name: 'Rack B-2', zone: 'Zone B'),
        Location(id: 'LOC-3', name: 'Floor Section 1', zone: 'Zone A'),
      ]);
    }

    if (itemBox.isEmpty) {
      await itemBox.addAll([
        Item(id: 'ITEM-1', sku: 'SKU-1000', name: 'Cotton Yarn 30s', unit: 'kg'),
        Item(id: 'ITEM-2', sku: 'SKU-1001', name: 'Polyester Yarn 150D', unit: 'kg'),
        Item(id: 'ITEM-3', sku: 'SKU-1002', name: 'Denim Fabric Roll', unit: 'meters'),
      ]);
    }

    setState(() {});
  }

  void _openSession(Location location) async {
    final sessionBox = Hive.box<CountSession>('sessions');

    // Purana open session dhoondo
    CountSession? existing;
    try {
      existing = sessionBox.values.firstWhere(
            (s) => s.locationId == location.id && s.status == 'open',
      );
    } catch (_) {
      existing = null;
    }

    if (existing != null) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SessionListScreen(sessionId: existing!.id),
        ),
      );
      return;
    }

    // Naya session banao
    final session = CountSession(
      id: 'SESSION-${DateTime.now().millisecondsSinceEpoch}',
      locationId: location.id,
      startedAt: DateTime.now(),
    );
    await sessionBox.add(session);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SessionListScreen(sessionId: session.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locBox = Hive.box<Location>('locations');
    return Scaffold(
      appBar: AppBar(title: const Text('Pick Location')),
      body: ValueListenableBuilder(
        valueListenable: locBox.listenable(),
        builder: (context, Box<Location> box, _) {
          if (box.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final loc = box.getAt(index)!;
              return ListTile(
                leading: const Icon(Icons.warehouse),
                title: Text(loc.name),
                subtitle: Text(loc.zone),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openSession(loc),
              );
            },
          );
        },
      ),
    );
  }
}