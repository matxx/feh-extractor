# Common-Delivery-ArenaMap

Files: `files/assets/Common/Delivery/ArenaMap/*.bin.lz`, dumped by `DeliveryArenaMap`.

Arena map rotations: map ids with their availability. Parent of the other delivery lists of the same layout.

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |
