# Common-SRPG-StagePuzzle

Files: `files/assets/Common/SRPG/StagePuzzle/*.bin.lz`, dumped by `StagePuzzle`.

Tactics Drills (`stage_puzzle`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_avail` | `avail` |  |
| ? | `u32` | `sort_id1` | 0xBF35E827 |
| ? | `u32` | `sort_id2` | 0xF6336EB6 |
| ? | `u32` | `difficulty` | 0xF2103821 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_scenario` | `scenario` |  |
