# Common-Occupation-World

Files: `files/assets/Common/Occupation/World/*.bin.lz`, dumped by `OccupationWorld`.

Grand Conquests worlds (`gc_world_definition`). Strings use the GC cipher.

## `AREA_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `node_id` | 0x4B9C4F00 |
| 0x04 | `u32` | `x` | 0x5E426F3A |
| 0x08 | `u32` | `y` | 0x0F1EDB30 |
| 0x0C | `bool` | `is_base` | 0x10 |
| 0x0D | `u8` | `army` | 0x01 |
| 0x0E | `u16` | `area_no` | 0xF783 |
| 0x10 | see `read_area_bonuses` | `area_bonuses` |  |
| ? | ID string pointer | `adjacent_area_bonus` | 36-byte cipher |
| ? | ID string pointer | `map_id` | 36-byte cipher |
| ? | `u32` | `neighbour_count` | 0x6E5DB6B0 |
| ? | see `read_neighbours` | `neighbours` |  |
