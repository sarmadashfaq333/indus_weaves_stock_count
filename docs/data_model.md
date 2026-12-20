# Indus Weaves Stock Count - Data Model

## Entities

### 1. Location
| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique location ID |
| name | String | e.g. "Rack A-1", "Floor Section 2" |
| zone | String | Warehouse zone |
| updatedAt | DateTime | Last modified |

### 2. Item
| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Unique item ID |
| sku | String | Stock keeping unit code |
| name | String | Yarn / fabric name |
| unit | String | kg, meters, rolls |
| updatedAt | DateTime | Last modified |

### 3. CountSession
| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Session ID |
| locationId | String | FK to Location |
| startedAt | DateTime | Session start |
| completedAt | DateTime? | Session end |
| status | String | open / completed / synced |
| syncStatus | SyncStatus | pending / syncing / synced / failed |
| conflictMarker | bool | True if conflict detected on sync |

### 4. CountLine
| Field | Type | Description |
|-------|------|-------------|
| id | String (UUID) | Line ID |
| sessionId | String | FK to CountSession |
| itemId | String | FK to Item |
| countedQty | double | Physical counted quantity |
| systemQty | double? | Expected quantity from system |
| syncStatus | SyncStatus | pending / syncing / synced / failed |
| conflictMarker | bool | True if server value differs |
| updatedAt | DateTime | Last modified |

### 5. SyncStatus (Enum)
- `pending` - not yet synced
- `syncing` - currently syncing
- `synced` - successfully synced
- `failed` - sync failed

## Relationships
- Location 1 → N CountSession
- CountSession 1 → N CountLine
- Item 1 → N CountLine