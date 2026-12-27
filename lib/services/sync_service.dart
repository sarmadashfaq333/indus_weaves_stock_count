import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import '../../models/count_session.dart';
import '../../models/count_line.dart';

class SyncService {
  final String baseUrl;
  final http.Client client;

  SyncService({required this.baseUrl, http.Client? client})
      : client = client ?? http.Client();

  Future<void> syncAll() async {
    final sessionBox = Hive.box<CountSession>('sessions');
    final lineBox = Hive.box<CountLine>('count_lines');

    for (final session in sessionBox.values) {
      if (session.syncStatus == 'synced') continue;

      final lines =
      lineBox.values.where((l) => l.sessionId == session.id).toList();

      final payload = {
        'id': session.id,
        'locationId': session.locationId,
        'startedAt': session.startedAt.toIso8601String(),
        'lines': lines
            .map((l) => {
          'id': l.id,
          'itemId': l.itemId,
          'countedQty': l.countedQty,
          'updatedAt': l.updatedAt.toIso8601String(),
        })
            .toList(),
      };

      try {
        final response = await client.post(
          Uri.parse('$baseUrl/sync'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );

        if (response.statusCode == 200) {
          session.syncStatus = 'synced';
          session.conflictMarker = false;
        } else if (response.statusCode == 409) {
          session.syncStatus = 'conflict';
          session.conflictMarker = true;
        } else {
          session.syncStatus = 'pending';
        }
      } catch (_) {
        session.syncStatus = 'pending';
      }

      await session.save();
    }
  }
}