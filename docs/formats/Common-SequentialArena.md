# Common-SequentialArena

Files: `files/assets/Common/SequentialArena/*.bin.lz`, dumped by `SequentialArena`.

Arena Assault weeks. Two kinds of files share the folder:
- the schedule (`aEgjRW=39q`): a count followed by `{ id_tag, start, finish }` entries;
- the week details: a list of weeks, each labelled in the string table of the file (`_tag`), followed by
  schedule entries without times (not dumped).
Strings use the VG cipher.

## `CHAIN_REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `wins` | 0x7681D3B6 |
| 0x04 | `u32` | `payload_size` | 0x230D54F8 |
| 0x08 | see `read_chain_reward` | `reward` |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `battle_count` |  |
| 0x04 | `u32` | `reward_count` |  |
| 0x08 | `u32` | `chain_count` | 0x8FE7D825 |
| 0x0C | `u32` | `max_retreats` | 0x6286EE95 |
| 0x10 | see `read_rewards` | `rewards` |  |
| ? | see `read_chain_rewards` | `chain_rewards` |  |

## `REWARD_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `score_kind` |  |
| 0x04 | see `read_score_range` | `score_range` |  |
| ? | `u32` | `orb_count` |  |
| ? | `u32` | `payload_size` |  |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_reward` | `-8` |  |

## `SCHEDULE_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` | 36-byte cipher |
| 0x08 | timestamp (int64) | `start` |  |
| 0x10 | timestamp (int64) | `finish` |  |
