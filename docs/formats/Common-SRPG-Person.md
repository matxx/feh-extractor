# Common-SRPG-Person

Files: `files/assets/Common/SRPG/Person/*.bin.lz`, dumped by `Person`.

Heroes (`hero_definition`). Since 7.9: `legendary.ae_reinforcement` and a 15th skill slot per rarity (index 6,
since 7.10). `ae_reinforcement` (bit 0x02 of the flags byte that holds `ae_extra`) marks the Aether Raids
reinforcement heroes, introduced in book 9 with Rune. `face_folder` and `unit_folder` (HertzDevil's
`face_name` and `face_name2`) name the folders of the portraits (`Common/Face/`) and of the map sprites
(`Common/Unit/`); they differ only for a few units, which share the portrait of another one. The Resplendent
portraits are in `Common/Face/<face_folder>EX01/`.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `roman` |  |
| 0x10 | ID string pointer | `face_folder` |  |
| 0x18 | ID string pointer | `unit_folder` |  |
| 0x20 | see `read_legendary` | `legendary` |  |
| 0x28 | see `read_dragonflowers` | `dragonflowers` |  |
| 0x30 | timestamp (int64) | `timestamp` | 0xBDC1E742E9B6489B |
| 0x38 | `u32` | `id_num` | 0x5F6E4E18 |
| 0x3C | `u32` | `version_num` | 0x2E193A3C |
| 0x40 | `u32` | `sort_value` | 0x2A80349B |
| 0x44 | `u32` | `origins` | 0xE664B808 |
| 0x48 | `u8` | `weapon_type` | 0x06 |
| 0x49 | `u8` | `tome_class` | 0x35 |
| 0x4A | `u8` | `move_type` | 0x2A |
| 0x4B | `u8` | `series` | 0x43 |
| 0x4C | `u8` | `random_pool` | 0xA1 |
| 0x4D | `bool` | `permanent_hero` | 0xC7 |
| 0x4E | `u8` | `base_vector_id` | 0x3D |
| 0x4F | `bool` | `refresher` | 0xFF |
| 0x50 | padding / unknown (8 bytes) |  |  |
| 0x58 | `stats_tuple` | `base_stats` |  |
| 0x68 | `stats_tuple` | `growth_rates` |  |
| 0x78 | see `read_skills` | `skills` |  |

## `LEGENDARY_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `duo_skill_id` |  |
| 0x08 | `stats_tuple` | `bonus_effect` |  |
| 0x18 | `u8` | `kind` | 0x21 |
| 0x19 | `u8` | `element` | 0x05 |
| 0x1A | `u8` | `bst` | 0x0F |
| 0x1B | `bool` | `pair_up` | 0x80 |
