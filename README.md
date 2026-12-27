# Indus Weaves Field Stock Count App

Offline-first Flutter application for Indus Weaves Exports warehouse staff.

## Task 1: Data Model and Architecture Decision
- `docs/data_model.md` — Location, Item, CountSession, CountLine, SyncStatus
- `docs/adr_001_storage_choice.md` — Hive vs sqflite (Hive chosen)
- `scripts/generate_sample_data.dart` — sample data generator

## Task 2: Stock Count Forms
- Location Picker, Session List, Count Entry Form
- Validation: empty item, negative quantity, duplicate line
- Hive persistence across restarts

## Task 3: Sync Engine

### Sync Payload
Each session sent as JSON with id, locationId, startedAt, lines array.

### Conflict Rule
When the server returns 409 Conflict:
1. `session.conflictMarker = true`
2. `session.syncStatus = 'conflict'`
3. UI shows a red Conflict badge and banner
4. User must review and resolve manually

### Sync Status Values
- `pending` (orange) — waiting to sync
- `synced` (green) — successfully synced
- `conflict` (red) — server reported conflict

### Sync Flow
1. Tap sync button on session screen
2. SyncService reads all non-synced sessions
3. POST to `/sync` endpoint
4. 200 → synced, 409 → conflict, error → pending

### Unit Tests
`test/sync_service_test.dart` — mocked client tests for success, failure, conflict