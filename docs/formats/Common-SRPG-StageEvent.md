# Common-SRPG-StageEvent

Files: `files/assets/Common/SRPG/StageEvent/*.bin.lz`, dumped by `StageEvent`.

Special maps, Hero Battles and Rival Domains (`stage_event`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `banner_id` |  |
| 0x10 | ID string pointer | `rd_tag` |  |
| 0x18 | ID string pointer | `rd_bonus` |  |
| 0x20 | ID string pointer | `_unknown1` |  |
| 0x28 | see `read_avail` | `avail` |  |
| ? | `u32` | `sort_id1` | 0xA2BDF0B7 |
| ? | `u32` | `sort_id2` | 0xFE6EF6B7 |
| ? | see `read_scenarios` | `scenarios` |  |
| ? | `u32` | `scenario_count` | 0xFDBFB266 |
| ? | padding / unknown (1 bytes) |  |  |
| ? | `bool` | `rival_domains` | 0x34 |
| ? | padding / unknown (2 bytes) |  |  |
