# Common-FriendDouble

Files: `files/assets/Common/FriendDouble/*.bin.lz`, dumped by `FriendDouble`.

FriendDouble seasons. Like the 7.9 dumps, the unknown fields are not dumped (they hold 0) except `_unknown20`,
an undecoded pointer (to a quest-like struct: availability and `quest_definition`) dumped as its offset in the
file, and `_unknown21`, an 8-byte struct of zeros dumped as `{}`.

## `AVAIL_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0xDC0DA236C537F660 |
| 0x08 | timestamp (int64) | `finish` | 0xC8AD692AFABD56E9 |
| 0x10 | `i64` | `avail_sec` | 0x7311F0404108A6E0 |
| 0x18 | `i64` | `cycle_sec` | 0x6B227EC9D51B5721 |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `season_id` |  |
| 0x08 | ID string pointer | `unit_id` |  |
| 0x10 | ID string pointer | `map_id` |  |
| 0x18 | padding / unknown (8 bytes) |  |  |
| 0x20 | see `read_avail_fields` | `avail` |  |
| ? | padding / unknown (8 bytes) |  |  |
| ? | `u32` | `origins` | 0xEEF39318 |
| ? | padding / unknown (60 bytes) |  |  |
| ? | see `read_unknown20` | `_unknown20` |  |
| ? | see `read_unknown21` | `_unknown21` |  |
| ? | see `read_rewards` | `score_rewards` |  |
| ? | see `read_rewards` | `rank_rewards` |  |
| ? | padding / unknown (8 bytes) |  |  |

## `REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x074E3805 |
| ? | `i32` | `range_lo` | 0x17086719 |
| ? | `i32` | `range_hi` | 0x0B5C1465 |
| ? | padding / unknown (4 bytes) |  |  |
