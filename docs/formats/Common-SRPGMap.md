# Common-SRPGMap

Files: `files/assets/Common/SRPGMap/*.bin.lz`, dumped by `SrpgMap`.

Maps (`map_definition`). Since 7.10 (v0710a): an 8th skill slot per unit (index 6, attuned skill); 7 slots
before.

## `UNIT_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_skills` | `skills` |  |
| ? | ID string pointer | `accessory` |  |
| ? | see `read_position` | `pos` |  |
| ? | `u8` | `rarity` | 0x61 |
| ? | `u8` | `lv` | 0x2A |
| ? | `i8` | `cooldown_count` | 0x1E |
| ? | `i8` | `max_cooldown_count` | 0x9B |
| ? | `stats_tuple` | `stats` |  |
| ? | `i8` | `start_turn` | 0xCF |
| ? | `i8` | `movement_group` | 0xF4 |
| ? | `i8` | `movement_delay` | 0x95 |
| ? | `bool` | `break_terrain` | 0x71 |
| ? | `bool` | `tether` | 0xB8 |
| ? | `u8` | `true_lv` | 0x85 |
| ? | `bool` | `is_enemy` | 0xD0 |
| ? | padding / unknown (1 bytes) |  |  |
| ? | ID string pointer | `spawn_check` |  |
| ? | `i8` | `spawn_count` | 0x0A |
| ? | `i8` | `spawn_turns` | 0x0A |
| ? | `i8` | `spawn_target_remain` | 0x2D |
| ? | `i8` | `spawn_target_kills` | 0x5B |
| ? | padding / unknown (4 bytes) |  |  |
