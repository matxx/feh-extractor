# Common-SkyCastle-BattleData

Files: `files/assets/Common/SkyCastle/BattleData/*.bin.lz`, dumped by `SkyCastleBattleData`.

Aether Raids weeks (a `TaggedList`). `_unknown5`, `_unknown6` and `_unknown7` are undecoded pointers, dumped as
their offset in the file like the 7.9 dumps.

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |
| 0x20 | padding / unknown (8 bytes) |  |  |

## `DAILY_BONUS_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `_unknown2` |  |
| 0x08 | ID string pointer | `_unknown3` |  |
| 0x10 | `u32` | `payload_size` | 0x6BAEFF5E |
| 0x14 | padding / unknown (4 bytes) |  |  |
| 0x18 | see `read_reward` | `[-8, 1806630750]` |  |
| ? | ID string pointer | `reward_id` |  |
| ? | ID string pointer | `_unknown4` |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_structures` | `bonus_structures` |  |
| ? | see `read_structures` | `bonus_structures_next` |  |
| ? | see `read_heroes` | `["bonus_heroes", 144, 985392952]` |  |
| ? | see `read_heroes` | `["bonus_heroes_next", 140, 1160586647]` |  |
| ? | see `read_offset` | `_unknown5` |  |
| ? | see `read_list` | `["rewards", 128, 2704268026, :read_reward_range]` |  |
| ? | see `read_list` | `["daily_bonuses", 124, 1264035750, :read_daily_bonus]` |  |
| ? | see `read_list` | `["tiers", 120, 1512414889, :read_tier]` |  |
| ? | see `read_offset` | `_unknown6` |  |
| ? | see `read_offset` | `_unknown7` |  |
| ? | see `read_avail_fields` | `avail` |  |
| ? | see `read_avail_fields` | `avail_next` |  |
| ? | `u32` | `bonus_heroes_count` | 0x3ABBE738 |
| ? | `u32` | `bonus_heroes_next_count` | 0x452D2597 |
| ? | `u32` | `reward_count` | 0xA12FDAFA |
| ? | `u32` | `daily_bonus_count` | 0x4B57A7A6 |
| ? | `u32` | `tier_count` | 0x5A259EA9 |
| ? | `i32` | `bonus_book` | 0x87335079 |
| ? | `i32` | `bonus_book_next` | 0x0E538D25 |
| ? | `bool` | `is_chaos` | 0x59 |
| ? | `bool` | `is_chaos_next` | 0x0D |
| ? | padding / unknown (2 bytes) |  |  |

## `RANGE_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `score_hi` | `3438799653` |  |
| ? | see `score_lo` | `3800110157` |  |
| ? | see `tier_hi` | `990168762` |  |
| ? | see `tier_lo` | `3097251502` |  |

## `REWARD_TAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `payload_size` | 0x1982DC81 |
| 0x04 | see `read_reward` | `[-4, 428006529]` |  |
| ? | ID string pointer | `reward_id` |  |
| ? | ID string pointer | `_unknown1` |  |

## `TIER_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `tier` | 0x831CE18D |
| 0x04 | `i32` | `lift_minimum` | 0xD20139B4 |
| 0x08 | `i32` | `lift_reset` | 0xE5AE3EC8 |
| 0x0C | `i32` | `fort_lv_bonus` | 0x58D0C386 |
