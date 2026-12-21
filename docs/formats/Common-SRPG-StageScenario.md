# Common-SRPG-StageScenario

Files: `files/assets/Common/SRPG/StageScenario/*.bin.lz`, dumped by `StageScenario`.

Story chapters and Paralogues (`stage_scenario_list`), each with up to 3 map lists (one per difficulty).

`sort_offset` (since book 11; `_unknown2` before, unsigned) is added to `sort_id` to place a chapter in the
Paralogues list, sorted by decreasing `sort_id`: only Xenologue 1 (`CXX01`) has one, -10, which puts it below
Paralogue 1 (`CX000`) instead of between Paralogues 2 and 3. FehWikiBot names it `sort_id`, and `sort_id`
`num_id`.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `_unknown5` |  |
| 0x10 | ID string pointer | `after_url` |  |
| 0x18 | see `read_avail` | `avail` |  |
| ? | see `opt_i32` | `sort_offset` | 0x3983F63D |
| ? | `u32` | `sort_id` | 0xB8884244 |
| ? | `u8` | `is_paralogue` | 0xB6 |
| ? | padding / unknown (3 bytes) |  |  |
| ? | see `opt_u8` | `_unknown3` | 0x3E |
| ? | see `opt_u8` | `_unknown4` | 0xFD |
| ? | `u8` | `book` | 0x29 |
| ? | padding / unknown (1 bytes) |  |  |
| ? | see `read_maps` | `maps` |  |

## `MAP_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_prerequisites` | `prerequisites` |  |
| ? | `u32` | `prereq_count` | 0x092DFD01 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_map_scenarios` | `scenarios` |  |
| ? | see `read_flags` | `flags` |  |
| ? | `u32` | `scenario_count` | 0x2F416DFF |
| ? | `bool` | `is_paralogue` | 0xC4 |
| ? | padding / unknown (3 bytes) |  |  |
