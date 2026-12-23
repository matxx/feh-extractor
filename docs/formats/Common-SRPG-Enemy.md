# Common-SRPG-Enemy

Files: `files/assets/Common/SRPG/Enemy/*.bin.lz`, dumped by `Enemy`.

Enemy-only units (`enemy_definition`). FehWikiBot names `is_npc` `is_kiran` (and does not read it).
`face_folder` and `unit_folder`: see `Person`.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `roman` |  |
| 0x10 | ID string pointer | `face_folder` |  |
| 0x18 | ID string pointer | `unit_folder` |  |
| 0x20 | ID string pointer | `top_weapon` |  |
| 0x28 | ID string pointer | `assist1` |  |
| 0x30 | ID string pointer | `assist2` |  |
| 0x38 | ID string pointer | `_unknown1` |  |
| 0x40 | timestamp (int64) | `timestamp` | 0xBDC1E742E9B6489B |
| 0x48 | `u32` | `id_num` | 0x422F41D4 |
| 0x4C | see `read_is_npc` | `is_npc` |  |
| ? | `u8` | `weapon_type` | 0xE4 |
| ? | `u8` | `tome_class` | 0x81 |
| ? | `u8` | `move_type` | 0x0D |
| ? | `bool` | `random_allowed` | 0xC4 |
| ? | `bool` | `is_boss` | 0x6A |
| ? | `bool` | `refresher` | 0x2A |
| ? | `bool` | `is_enemy` | 0x13 |
| ? | padding / unknown (1 bytes) |  |  |
| ? | `stats_tuple` | `base_stats` |  |
| ? | `stats_tuple` | `growth_rates` |  |
