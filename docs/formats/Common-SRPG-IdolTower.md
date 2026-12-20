# Common-SRPG-IdolTower

Files: `files/assets/Common/SRPG/IdolTower/*.bin.lz`, dumped by `IdolTower`.

Hall of Forms (`idol_tower`). Since 7.9: `chambers.list[].skill_id_num_min` (-1, or the `id_num` of a skill).

`passive_filter_mode` follows the conditions on the skills of the foes: 1 in chambers 0 to 12 (none), 2 in
chambers 13 to 24 (`passive_min_sp`, 240 then 300 from 21) and 3 in chamber 25 (`passive_min_sp` and
`skill_id_num_min`). HertzDevil's dumps name it `passive_count`, but it is not the number of passives of the
foes (only a weapon in chambers 0 to 2, 4 to 6 skills in 3 to 9). FehWikiBot reads it as `passive` with XOR
0x42 instead of 0x43, which gives 0, 3, 2 instead of 1, 2, 3.

Layouts: before v0908a, a chamber has no `skill_id_num_min` (nor the 4 bytes after it, `CHAMBER_FIELDS_0700`);
from v0908a, `CHAMBER_FIELDS`.

## `CHAMBER_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | padding / unknown (8 bytes) |  |  |
| 0x10 | `u32` | `id_num` | 0xAC3AB736 |
| 0x14 | `u8` | `difficulty` | 0xCB |
| 0x15 | `u8` | `rarity` | 0x69 |
| 0x16 | `u16` | `true_lv` | 0x006E |
| 0x18 | `u16` | `hp_factor` | 0x1618 |
| 0x1A | padding / unknown (6 bytes) |  |  |
| 0x20 | `bool` | `generic_foes` | 0xD3 |
| 0x21 | `bool` | `fixed_classes` | 0x3B |
| 0x22 | `bool` | `allow_refines` | 0x7F |
| 0x23 | `u8` | `passive_filter_mode` | 0x43 |
| 0x24 | `u32` | `passive_min_sp` | 0x4B722738 |
| 0x28 | `i32` | `skill_id_num_min` | 0x00138A93 |
| 0x2C | padding / unknown (4 bytes) |  |  |
| 0x30 | see `read_chamber_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0xAE4D663F |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_suffixes` | `reward_id_suffix` |  |

## `CHAMBER_FIELDS_0700`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | padding / unknown (8 bytes) |  |  |
| 0x10 | `u32` | `id_num` | 0xAC3AB736 |
| 0x14 | `u8` | `difficulty` | 0xCB |
| 0x15 | `u8` | `rarity` | 0x69 |
| 0x16 | `u16` | `true_lv` | 0x006E |
| 0x18 | `u16` | `hp_factor` | 0x1618 |
| 0x1A | padding / unknown (6 bytes) |  |  |
| 0x20 | `bool` | `generic_foes` | 0xD3 |
| 0x21 | `bool` | `fixed_classes` | 0x3B |
| 0x22 | `bool` | `allow_refines` | 0x7F |
| 0x23 | `u8` | `passive_filter_mode` | 0x43 |
| 0x24 | `u32` | `passive_min_sp` | 0x4B722738 |
| 0x28 | see `read_chamber_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0xAE4D663F |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_suffixes` | `reward_id_suffix` |  |

## `DAILY_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_daily_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x33287F60 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | ID string pointer | `reward_id` |  |
| ? | padding / unknown (16 bytes) |  |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_avail` | `avail` |  |
| ? | see `read_avail` | `forma_soul_avail` |  |
| ? | see `read_forma` | `forma` |  |
| ? | see `read_chambers` | `chambers` |  |
| ? | see `read_daily_bonuses` | `daily_bonuses` |  |
| ? | `u32` | `skill_id_num_hide` | 0x8C641ADC |
| ? | see `opt_u8` | `_unknown1` | 0x56 |
| ? | `bool` | `is_revival` | 0x04 |
| ? | padding / unknown (2 bytes) |  |  |

## Names before v0800a

Book 7 is dumped with the names of HertzDevil's dumps for these fields:

| Field | HertzDevil field | Type | XOR key |
| --- | --- | --- | --- |
| `passive_filter_mode` | `passive_count` | `u8` | 0x43 |
