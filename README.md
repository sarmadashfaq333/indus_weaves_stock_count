\# Indus Weaves Field Stock Count App



Offline-first Flutter application for Indus Weaves Exports warehouse staff to count yarn and fabric stock without network connectivity.



\## Task 1: Data Model and Architecture Decision



\### Project Structure

\- `docs/data\_model.md` — data model (Location, Item, CountSession, CountLine, SyncStatus)

\- `docs/adr\_001\_storage\_choice.md` — architecture decision record (Hive vs sqflite)

\- `scripts/generate\_sample\_data.dart` — sample data generator script



\### Data Model Summary

The model covers:

\- \*\*Location\*\* — warehouse racks and zones

\- \*\*Item\*\* — yarn and fabric SKUs

\- \*\*CountSession\*\* — a counting session at a location with sync status

\- \*\*CountLine\*\* — individual counted quantities with conflict marker

\- \*\*SyncStatus\*\* — pending / syncing / synced / failed



Each CountSession and CountLine includes a `syncStatus` field and a `conflictMarker` boolean for offline sync support.



\### Architecture Decision

We chose \*\*Hive\*\* over sqflite for local storage. Trade-off: simpler offline-first development and less migration overhead, accepting weaker relational integrity (manual relationship cleanup). See `docs/adr\_001\_storage\_choice.md` for full details.



\### Running the Sample Data Generator

```bash

dart run scripts/generate\_sample\_data.dart

