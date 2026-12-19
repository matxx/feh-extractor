# Common-SRPG-Skill

Files: `files/assets/Common/SRPG/Skill/*.bin.lz`, dumped by `Skill`.

Skills (`skill_definition`). `distant_counter` is stored at the end of the struct but dumped after
`target_either`, like HertzDevil's dumps.

Since 7.9: `skill_params3` (before `skill_params`), `unknown2`...`unknown5` (4 uint32 bit fields after
`mov_adaptive`), and `unknown6`...`unknown10` (after `seers_snare_avail`).

## `CLASS_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `wep_effective` | 0x23BE3D43 |
| 0x04 | `u32` | `mov_effective` | 0x823FDAEB |
| 0x08 | `u32` | `wep_shield` | 0xAABAB743 |
| 0x0C | `u32` | `mov_shield` | 0x0EBEF25B |
| 0x10 | `u32` | `wep_eff_weakness` | 0x005A02AF |
| 0x14 | `u32` | `mov_eff_weakness` | 0xB269B819 |
| 0x18 | `u32` | `wep_weakness` | 0x647F9ECD |
| 0x1C | `u32` | `mov_weakness` | 0xB7064176 |
| 0x20 | `u32` | `wep_adaptive` | 0x494E2629 |
| 0x24 | `u32` | `mov_adaptive` | 0xEE6CEF2E |
| 0x28 | `u32` | `unknown2` | 0x68F6029C |
| 0x2C | `u32` | `unknown3` | 0xC49E0D1E |
| 0x30 | `u32` | `unknown4` | 0x3128991D |
| 0x34 | `u32` | `unknown5` | 0x63B8544C |

## `EFFECT_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `timing_id` | 0x9C776648 |
| 0x04 | `u32` | `ability_id` | 0x72B07325 |
| 0x08 | `u32` | `limit1_id` | 0x0EBDB832 |
| 0x0C | see `read_limit_params` | `limit1_params` |  |
| ? | `u32` | `limit2_id` | 0x0EBDB832 |
| ? | see `read_limit_params` | `limit2_params` |  |
| ? | `u32` | `target_wep` | 0x409FC9D7 |
| ? | `u32` | `target_mov` | 0x6C64D122 |
| ? | ID string pointer | `passive_next` |  |
| ? | timestamp (int64) | `timestamp` | 0xED3F39F93BFE9F51 |
| ? | `u8` | `random_allowed` | 0x10 |
| ? | `u8` | `min_lv` | 0x90 |
| ? | `u8` | `max_lv` | 0x24 |
| ? | `bool` | `tt_inherit_base` | 0x19 |
| ? | `u8` | `random_mode` | 0xBE |
| ? | padding / unknown (3 bytes) |  |  |
| ? | `u32` | `limit3_id` | 0x0EBDB832 |
| ? | see `read_limit_params` | `limit3_params` |  |
| ? | `u8` | `range_shape` | 0x5C |
| ? | `bool` | `target_either` | 0xA7 |
| ? | see `read_distant_counter` | `distant_counter` |  |
| ? | `i8` | `canto_range` | 0x41 |
| ? | `u8` | `pathfinder_range` | 0xBE |
| ? | `bool` | `arcane_weapon` | 0xAA |
| ? | `bool` | `unknown1` | 0x00 |
| ? | `bool` | `seers_snare_avail` | 0x3D |
| ? | `u8` | `unknown6` | 0x3C |
| ? | padding / unknown (1 bytes) |  |  |
| ? | `u8` | `unknown7` | 0xD0 |
| ? | `u8` | `unknown8` | 0x9D |
| ? | `u8` | `unknown9` | 0xCF |
| ? | `u32` | `unknown10` | 0x6444DAF4 |

## `PROPERTY_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `id_num` | 0xC6A53A23 |
| 0x04 | `u32` | `sort_id` | 0x8DDBF8AC |
| 0x08 | `u32` | `icon_id` | 0xC6DF2173 |
| 0x0C | `u32` | `wep_equip` | 0x35B99828 |
| 0x10 | `u32` | `mov_equip` | 0xAB2818EB |
| 0x14 | `u32` | `sp_cost` | 0xC031F669 |
| 0x18 | `u8` | `category` | 0xBC |
| 0x19 | `u8` | `tome_class` | 0xF1 |
| 0x1A | `bool` | `exclusive` | 0xCC |
| 0x1B | `bool` | `enemy_only` | 0x4F |
| 0x1C | `u8` | `range` | 0x56 |
| 0x1D | `u8` | `might` | 0xD2 |
| 0x1E | `i8` | `cooldown_count` | 0x56 |
| 0x1F | `bool` | `assist_cd` | 0xF2 |
| 0x20 | `bool` | `healing` | 0x95 |
| 0x21 | `u8` | `skill_range` | 0x09 |
| 0x22 | `u16` | `score` | 0xA232 |
| 0x24 | `u8` | `promotion_tier` | 0xE0 |
| 0x25 | `u8` | `promotion_rarity` | 0x75 |
| 0x26 | `bool` | `refined` | 0x02 |
| 0x27 | `u8` | `refine_sort_id` | 0xFC |

## `STATS_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `stats_tuple` | `stats` |  |
| 0x10 | `stats_tuple` | `class_params` |  |
| 0x20 | `stats_tuple` | `combat_buffs` |  |
| 0x30 | `stats_tuple` | `skill_params3` |  |
| 0x40 | `stats_tuple` | `skill_params` |  |
| 0x50 | `stats_tuple` | `skill_params2` |  |
| 0x60 | `stats_tuple` | `refine_stats` |  |
