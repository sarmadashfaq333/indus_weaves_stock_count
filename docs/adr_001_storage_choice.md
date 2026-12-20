# ADR 001: Local Storage Choice

## Status
Accepted

## Context
The app must work fully offline on warehouse floor Android devices. Data includes locations, items, count sessions and count lines. We need reliable local storage with fast reads and writes.

## Options Considered

### Option A: sqflite
- Relational SQLite database
- Pros: Strong relational integrity, SQL query power, easy joins for reports
- Cons: More boilerplate, manual migrations, schema changes harder

### Option B: Hive
- NoSQL key-value box storage
- Pros: Fast, simple Dart-native API, no SQL boilerplate, good for offline-first
- Cons: No relational joins, manual data integrity handling

## Decision
We choose **Hive** with typed adapters (`HiveType` / `HiveField`) and box-per-entity approach.

## Trade-off Accepted
We accept weaker relational integrity and manual relationship management (e.g., deleting a session must manually clean its count lines) in exchange for faster development, simple offline storage, and less schema migration overhead on a small 6-task timeline.

## Sync state handling
Each CountSession and CountLine carries a `syncStatus` field and a `conflictMarker` boolean. These are stored in the same Hive records so sync can be resumed after app restart.