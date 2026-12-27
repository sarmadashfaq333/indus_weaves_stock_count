import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/count_session.dart';
import '../models/count_line.dart';
import '../services/sync_service.dart';
import 'count_entry_form.dart';

class SessionListScreen extends StatefulWidget {
  final String sessionId;
  const SessionListScreen({super.key, required this.sessionId});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  bool _syncing = false;

  Future<void> _sync() async {
    setState(() => _syncing = true);
    final syncService = SyncService(baseUrl: 'http://localhost:8080');
    await syncService.syncAll();
    if (mounted) setState(() => _syncing = false);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'synced':
        return Colors.green;
      case 'conflict':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionBox = Hive.box<CountSession>('sessions');
    final lineBox = Hive.box<CountLine>('count_lines');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Count Session'),
        actions: [
          IconButton(
            icon: _syncing
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.sync),
            onPressed: _syncing ? null : _sync,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: sessionBox.listenable(),
        builder: (context, Box<CountSession> box, _) {
          final session =
          box.values.firstWhere((s) => s.id == widget.sessionId);
          final lines = lineBox.values
              .where((l) => l.sessionId == widget.sessionId)
              .toList();

          return Column(
            children: [
              ListTile(
                title: Text('Location: ${session.locationId}'),
                subtitle: Text(
                  'Started: ${session.startedAt.toString().substring(0, 16)}',
                ),
                trailing: Chip(
                  label: Text(session.syncStatus),
                  backgroundColor: _statusColor(session.syncStatus),
                ),
              ),
              if (session.conflictMarker)
                Container(
                  width: double.infinity,
                  color: Colors.red,
                  padding: const EdgeInsets.all(8),
                  child: const Text(
                    'Conflict detected — review before syncing again',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              const Divider(),
              Expanded(
                child: lines.isEmpty
                    ? const Center(child: Text('No lines yet. Add a count below.'))
                    : ListView.builder(
                  itemCount: lines.length,
                  itemBuilder: (context, index) {
                    final line = lines[index];
                    return ListTile(
                      title: Text('Item: ${line.itemId}'),
                      subtitle: Text('Qty: ${line.countedQty}'),
                      trailing: Chip(
                        label: Text(line.syncStatus),
                        backgroundColor: _statusColor(line.syncStatus),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CountEntryForm(sessionId: widget.sessionId),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Count'),
      ),
    );
  }
}