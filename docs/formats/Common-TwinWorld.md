# Common-TwinWorld

Files: `files/assets/Common/TwinWorld/*.bin.lz`, dumped by `TwinWorld`.

TwinWorld seasons. The enemy, interval and reward lists always have INTERVAL_COUNT entries (no count found in
the file). The XOR keys of the score fields come from their values, the same in every 7.9 season.

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |
| 0x20 | `u64` | `_unknown1` | 0x00000000000000B7 |

## `CHANGE_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `next_interval` | 0x6E8276AB |
| 0x04 | `u32` | `percentile_lo` | 0x57B77318 |
| 0x08 | `u32` | `percentile_hi` | 0x3C0E7041 |
| 0x0C | padding / unknown (4 bytes) |  |  |

## `ENEMY_INFO_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `interval` | 0xD8CD9C8B |
| 0x04 | see `read_growth_settings` | `thief_growth_settings` |  |
| ? | see `read_growth_settings` | `guardian_growth_settings` |  |
| ? | `i32` | `lv_offset1` | 0x03DB825D |
| ? | `i32` | `lv_offset2` | 0xB66C225C |
| ? | `i32` | `lv_offset3` | 0x75423459 |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `map_id` |  |
| 0x10 | see `read_list` | `["enemy_infos", :read_enemy_info]` |  |
| ? | see `read_list` | `["intervals", :read_interval]` |  |
| ? | see `read_list` | `["interval_rewards", :read_interval_reward]` |  |
| ? | see `read_avail_fields` | `avail` |  |
| ? | `i64` | `base_score1` | 0x00000000417B5309 |
| ? | `i64` | `base_score2` | 0x13728E9D5E3007DA |
| ? | `i64` | `base_score3` | 0x889F8292B3BA2636 |
| ? | `i64` | `lv_score_factor` | 0x8C34391F7E5F6C90 |
| ? | `i64` | `title_bonus` | 0x06C0FDFBB0567AE3 |
| ? | `i64` | `deployment_bonus` | 0x57F0EDF849F6A67C |
| ? | `i64` | `thief_bonus` | 0x88AEF27534152D77 |
| ? | `u64` | `bonus_origins` | 0xE0CB0101AFAB1D83 |
| ? | `u64` | `foe_origins` | 0xE0CB0101AFAB1D83 |
| ? | `u64` | `seed` | 0x3312083B1F3EB0D5 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | `i32` | `max_attempts` | 0x8FE2F7BA |
| ? | padding / unknown (16 bytes) |  |  |

## `INTERVAL_REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_reward` | `reward` |  |
| ? | `u32` | `interval` | 0x246FF2B3 |
| ? | `u32` | `interval2` | 0x7A8C4D28 |
| ? | `u32` | `payload_size` | 0xFB7117F5 |
| ? | padding / unknown (4 bytes) |  |  |
