# Common-Mission

Files: `files/assets/Common/Mission/*.bin.lz`, dumped by `Mission`.

Quests (`quest_group`).

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |

## `GROUP_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `title` |  |
| 0x10 | see `read_lists` | `lists` |  |
| ? | see `read_avail_fields` | `avail` |  |
| ? | padding / unknown (8 bytes) |  |  |
| ? | `u32` | `difficulties` | 0xEEB24E54 |
| ? | `u32` | `sort_id` | 0x7A394CFC |
| ? | `u32` | `id_num` | 0x7E92AD65 |
| ? | `bool` | `feh_pass_only` | 0xC1 |
| ? | padding / unknown (3 bytes) |  |  |

## `QUEST_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `quest_id` |  |
| 0x08 | ID string pointer | `common_id` |  |
| 0x10 | `u32` | `times` | 0x2CF17A0D |
| 0x14 | `u32` | `trigger` | 0xE33348DF |
| 0x18 | ID string pointer | `map_group` |  |
| 0x20 | `u32` | `game_mode` | 0x1C0CC0BA |
| 0x24 | `i32` | `difficulty` | 0xF30584BB |
| 0x28 | `i32` | `max_allies` | 0xABD9C6CA |
| 0x2C | `i32` | `survive` | 0xC2B141DE |
| 0x30 | see `read_unknown2` | `_unknown2` |  |
| ? | `u32` | `game_mode2` | 0x418E19A9 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | ID string pointer | `map_id` |  |
| ? | see `read_unit_match` | `unit_reqs` |  |
| ? | see `read_unit_match` | `foe_reqs` |  |
| ? | see `read_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x745AD662 |
| ? | padding / unknown (4 bytes) |  |  |

## `UNIT_MATCH_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `hero_id` |  |
| 0x08 | `i32` | `color` | 0x4D72AD65 |
| 0x0C | `i32` | `wep_type` | 0x66435BAC |
| 0x10 | `i32` | `mov_type` | 0xE629436F |
| 0x14 | `i16` | `lv` | 0x4F3F |
| 0x16 | padding / unknown (2 bytes) |  |  |
| 0x18 | `u16` | `blessing` | 0x7DB4 |
| 0x1A | `u16` | `blessed` | 0x76B2 |
| 0x1C | padding / unknown (4 bytes) |  |  |
