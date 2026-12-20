# Common-SRPG-BlessingGarden

Files: `files/assets/Common/SRPG/BlessingGarden/*.bin.lz`, dumped by `BlessingGarden`.

Blessed Gardens (`blessing_garden`). `_unknown1` (always 0, left out like the other unknown zeros) is a guessed
name.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_prerequisites` | `prerequisites` |  |
| ? | `u32` | `prereq_count` | 0x092DFD01 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_avail` | `avail` |  |
| ? | see `opt_u32` | `_unknown1` | 0xA07EB690 |
| ? | `u32` | `sort_id` | 0x86AB0591 |
| ? | `u32` | `season` | 0xE66B5B80 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_sequential_scenario` | `scenario` |  |

## Names before v0800a

Book 7 is dumped with the names of HertzDevil's dumps for these fields:

| Field | HertzDevil field | Type | XOR key |
| --- | --- | --- | --- |
| `keep_team` | `_unknown1` | `opt_u8` | 0xA5 |
