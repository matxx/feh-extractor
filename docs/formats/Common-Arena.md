# Common-Arena

Files: `files/assets/Common/Arena/*.bin.lz`, dumped by `Arena`.

Arena weeks (a `TaggedList`). Strings use the VG cipher. Like the 7.9 dumps, `_unknown*` fields are dumped only
when not 0. A pointer after `unknown3` to 3 encrypted 8-byte entries is not dumped (XOR keys unknown), nor are
the 8 unknown bytes after `legendary_index`.

## `COUNT_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `reward_count` |  |
| 0x04 | `u32` | `tier_count` |  |
| 0x08 | `u32` | `streak_count` |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` | 36-byte cipher |
| 0x08 | timestamp (int64) | `start` |  |
| 0x10 | timestamp (int64) | `finish` |  |
| 0x18 | `u32` | `retreat_count` | 0xF4648B96 |
| 0x1C | `u32` | `bonus_book` | 0xDD69C9F2 |
| 0x20 | `i32` | `legendary_index` | 0xE86D171A |
| 0x24 | padding / unknown (8 bytes) |  |  |
| 0x2C | `u32` | `reward_count` |  |
| 0x30 | `u32` | `tier_count` |  |
| 0x34 | `u32` | `streak_count` |  |
| 0x38 | `u64` | `unknown1` | 0x8DA24CB7B82F8AC9 |
| 0x40 | see `read_rewards` | `rewards` |  |
| ? | see `read_tiers` | `tiers` |  |
| ? | see `read_streaks` | `streaks` |  |
| ? | see `read_unknown2` | `unknown2` |  |
| ? | see `read_unknown3` | `unknown3` |  |

## `HEAD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` | 36-byte cipher |
| 0x08 | timestamp (int64) | `start` |  |
| 0x10 | timestamp (int64) | `finish` |  |
| 0x18 | `u32` | `retreat_count` | 0xF4648B96 |
| 0x1C | `u32` | `bonus_book` | 0xDD69C9F2 |

## `LIST_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_rewards` | `rewards` |  |
| ? | see `read_tiers` | `tiers` |  |
| ? | see `read_streaks` | `streaks` |  |
| ? | see `read_unknown2` | `unknown2` |  |
| ? | see `read_unknown3` | `unknown3` |  |

## `REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `score_kind` |  |
| 0x04 | see `read_pair` | `score_range` |  |
| ? | `u32` | `orb_count` |  |
| ? | `u32` | `payload_size` |  |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_reward` | `-8` |  |

## `STREAK_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `wins` |  |
| 0x04 | `u32` | `payload_size` |  |
| 0x08 | see `read_reward` | `-4` |  |

## `TIER_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `tier` |  |
| 0x04 | `u32` | `score_kind` |  |
| 0x08 | see `read_percentiles` | `percentiles` |  |

## `UNKNOWN3_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `_unknown5` | 0x88379988 |
| 0x04 | `u16` | `_unknown6` | 0x6E7A |
| 0x06 | `u16` | `_unknown7` | 0xEE9B |
| 0x08 | `u64` | `_unknown8` | 0xAB527B5BB083C8A8 |
