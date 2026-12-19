# Common-HeavenlyShootingStarShop

Files: `files/assets/Common/HeavenlyShootingStarShop/*.bin.lz`, dumped by `HeavenlyShootingStarShop`.

Celestial Stone shops (`Common/HeavenlyShootingStarShop/`).

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |
| 0x20 | padding / unknown (8 bytes) |  |  |

## `ENTRY_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x2B8A8BD4 |
| ? | `u16` | `cost` | 0xE147 |
| ? | `u16` | `max_count` | 0x1548 |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `currency` |  |
| 0x08 | see `read_avail_fields` | `avail` |  |
| ? | see `read_entries` | `entries` |  |
| ? | `u32` | `entry_count` | 0x2D089F09 |
| ? | padding / unknown (4 bytes) |  |  |
