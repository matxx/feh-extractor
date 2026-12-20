# Common-SRPG-SequentialTrialMainStory

Files: `files/assets/Common/SRPG/SequentialTrialMainStory/*.bin.lz`, dumped by `SequentialTrialMainStory`.

Story Chain Challenges (`sequential_trial_story`), with up to 3 lists of scenarios (one per difficulty).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_prerequisites` | `prerequisites` |  |
| ? | `u32` | `prereq_count` | 0x092DFD01 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_avail` | `avail` |  |
| ? | `u8` | `is_paralogue` | 0x86 |
| ? | padding / unknown (7 bytes) |  |  |
| ? | `u32` | `sort_id` | 0x69CBCDC0 |
| ? | `u8` | `book` | 0x1B |
| ? | padding / unknown (3 bytes) |  |  |
| ? | see `read_lists` | `lists` |  |

## Names before v0800a

Book 7 is dumped with the names of HertzDevil's dumps for these fields:

| Field | HertzDevil field | Type | XOR key |
| --- | --- | --- | --- |
| `keep_team` | `_unknown1` | `opt_u8` | 0xA5 |
