# Common-SRPG-StageEncount

Files: `files/assets/Common/SRPG/StageEncount.bin.lz`, dumped by `SrpgStageEncount`.

Training Tower strata of `Common/SRPG/StageEncount`.

## `CLEAR_REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `bool` | `is_great` | 0xB3 |
| 0x01 | `bool` | `_unknown1` | 0x45 |
| 0x02 | `u16` | `count` | 0xD5D3 |
| 0x04 | `u16` | `probability` | 0x39CD |
| 0x06 | padding / unknown (2 bytes) |  |  |

## `DAILY_REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `bool` | `is_crystal` | 0xDE |
| 0x01 | `bool` | `_unknown1` | 0x9A |
| 0x02 | `u16` | `count` | 0x6218 |
| 0x04 | `u16` | `probability` | 0xF61D |
| 0x06 | padding / unknown (2 bytes) |  |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_prerequisites` | `prerequisites` |  |
| ? | `u32` | `stratum` | 0x29A204F3 |
| ? | `u16` | `stamina` | 0x9A33 |
| ? | `u8` | `difficulty` | 0xD6 |
| ? | `u8` | `stars` | 0x63 |
| ? | `u8` | `min_lv` | 0x8C |
| ? | `u8` | `max_lv` | 0x04 |
| ? | `u8` | `skill_count` | 0x31 |
| ? | `bool` | `one_hero` | 0x80 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_clear_rewards` | `clear_rewards` |  |
| ? | see `read_daily_rewards` | `daily_rewards` |  |
