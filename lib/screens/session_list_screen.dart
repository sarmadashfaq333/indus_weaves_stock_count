import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/count_session.dart';
import '../models/count_line.dart';
import 'count_entry_form.dart';

class SessionListScreen extends StatefulWidget {
  final String sessionId;
  const SessionListScreen({super.key, required this.sessionId});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  @override
  Widget build(BuildContext context) {
    final sessionBox = Hive.box<CountSession>('sessions');
    final lineBox = Hive.box<CountLine>('count_lines');

    return Scaffold(
      appBar: AppBar(title: const Text('Count Session')),
      body: ValueListenableBuilder(
        valueListenable: lineBox.listenable(),
        builder: (context, Box<CountLine> box, _) {
          final session = sessionBox.values.firstWhere(
                (s) => s.id == widget.sessionId,
          );
          final lines = box.values
              .where((l) => l.sessionId == widget.sessionId)
              .toList();

          return Column(
            children: [
              ListTile(
                title: Text('Location: ${session.locationId}'),
                subtitle: Text(
                  'Started: ${session.startedAt.toString().substring(0, 16)}',
                ),
              ),
              const Divider(),
              Expanded(
                child: lines.isEmpty
                    ? const Center(
                  child: Text('No lines yet. Add a count below.'),
                )
                    : ListView.builder(
                  itemCount: lines.length,
                  itemBuilder: (context, index) {
                    final line = lines[index];
                    return ListTile(
                      title: Text('Item: ${line.itemId}'),
                      subtitle: Text('Qty: ${line.countedQty}'),
                      trailing: Text(line.syncStatus),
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