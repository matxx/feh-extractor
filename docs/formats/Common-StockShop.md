# Common-StockShop

Files: `files/assets/Common/StockShop/*.bin.lz`, dumped by `StockShop`.

Combat Manual shops (`Common/StockShop/`). `prerequisite` is the JSON path of another
target of the file, like `$[0].targets[1]`.

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |
| 0x20 | padding / unknown (8 bytes) |  |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `currency` |  |
| 0x08 | ID string pointer | `currency2` |  |
| 0x10 | see `read_avail_fields` | `avail` |  |
| ? | see `read_targets` | `targets` |  |
| ? | `u32` | `target_count` | 0x2D089F09 |
| ? | `bool` | `is_permanent` | 0xC1 |
| ? | `u8` | `part` | 0x7F |
| ? | padding / unknown (2 bytes) |  |  |

## `TARGET_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_reward` | `reward` |  |
| ? | see `read_prerequisite` | `prerequisite` |  |
| ? | `u32` | `payload_size` | 0x2B8A8BD4 |
| ? | `u32` | `cost` | 0x1549E147 |
