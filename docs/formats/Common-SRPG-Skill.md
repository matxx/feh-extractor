# Common-SRPG-Skill

Files: `files/assets/Common/SRPG/Skill/*.bin.lz`, dumped by `Skill`.

Skills (`skill_definition`). `distant_counter` is stored at the end of the struct (since v0810a) but dumped
after `target_either`, like HertzDevil's dumps.

Since 7.9: `skill_params3` (before `skill_params`), `unknown2`...`unknown5` (4 uint32 bit fields after
`mov_adaptive`), and `refresher`, `unknown7`...`unknown10` (after `seers_snare_avail`). `refresher` is set on
the skills that grant another action (Sing, Dance, Play and the other refresh assists, Emblem Byleth...);
FehWikiBot names it `savior`.

Layouts (struct size), each one adding fields to the previous one:
- before v0804a (0x160): `STATS_FIELDS_0700`, `CLASS_FIELDS_0700` and `EFFECT_FIELDS_0700` (`distant_counter`
  stored after `target_either`, XOR 0xDB; no `refresher`, `unknown7`...`unknown10`). Before v0710a,
  `unknown1` is XORed with 0x01 (as in HertzDevil's 7.8/7.9 dumps); since v0710a with 0x00
  (`EFFECT_FIELDS_0710`), as its stored value flipped then.
- v0804a...v0805c (0x168): `unknown2` and `unknown3` (`CLASS_FIELDS_0804`).
- v0806a...v0809c (0x180): `skill_params3`, `unknown4` and `unknown5`.
- since v0810a (0x188, latest): `distant_counter` moved to the end of the struct, `refresher`, `unknown7`...
  `unknown10`.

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

## `CLASS_FIELDS_0700`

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

## `CLASS_FIELDS_0804`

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

## `EFFECT_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `timing_id` | 0x9C776648 |
| 0x04 | `u32` | `ability_id` | 0x72B07325 |
| 0x08 | `u32` | `limit1_id` | 0x0EBDB832 |
| 0x0C | see `read_limit_params` | `limit1_params` |  |
| 0x10 | `u32` | `limit2_id` | 0x0EBDB832 |
| 0x14 | see `read_limit_params` | `limit2_params` |  |
| 0x18 | `u32` | `target_wep` | 0x409FC9D7 |
| 0x1C | `u32` | `target_mov` | 0x6C64D122 |
| 0x20 | ID string pointer | `passive_next` |  |
| 0x28 | timestamp (int64) | `timestamp` | 0xED3F39F93BFE9F51 |
| 0x30 | `u8` | `random_allowed` | 0x10 |
| 0x31 | `u8` | `min_lv` | 0x90 |
| 0x32 | `u8` | `max_lv` | 0x24 |
| 0x33 | `bool` | `tt_inherit_base` | 0x19 |
| 0x34 | `u8` | `random_mode` | 0xBE |
| 0x35 | padding / unknown (3 bytes) |  |  |
| 0x38 | `u32` | `limit3_id` | 0x0EBDB832 |
| 0x3C | see `read_limit_params` | `limit3_params` |  |
| 0x40 | `u8` | `range_shape` | 0x5C |
| 0x41 | `bool` | `target_either` | 0xA7 |
| 0x42 | see `read_distant_counter` | `distant_counter` |  |
| 0x42 | `i8` | `canto_range` | 0x41 |
| 0x43 | `u8` | `pathfinder_range` | 0xBE |
| 0x44 | `bool` | `arcane_weapon` | 0xAA |
| 0x45 | `bool` | `unknown1` | 0x00 |
| 0x46 | `bool` | `seers_snare_avail` | 0x3D |
| 0x47 | `bool` | `refresher` | 0x3C |
| 0x48 | padding / unknown (1 bytes) |  |  |
| 0x49 | `u8` | `unknown7` | 0xD0 |
| 0x4A | `u8` | `unknown8` | 0x9D |
| 0x4B | `u8` | `unknown9` | 0xCF |
| 0x4C | `u32` | `unknown10` | 0x6444DAF4 |

## `EFFECT_FIELDS_0700`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `timing_id` | 0x9C776648 |
| 0x04 | `u32` | `ability_id` | 0x72B07325 |
| 0x08 | `u32` | `limit1_id` | 0x0EBDB832 |
| 0x0C | see `read_limit_params` | `limit1_params` |  |
| 0x10 | `u32` | `limit2_id` | 0x0EBDB832 |
| 0x14 | see `read_limit_params` | `limit2_params` |  |
| 0x18 | `u32` | `target_wep` | 0x409FC9D7 |
| 0x1C | `u32` | `target_mov` | 0x6C64D122 |
| 0x20 | ID string pointer | `passive_next` |  |
| 0x28 | timestamp (int64) | `timestamp` | 0xED3F39F93BFE9F51 |
| 0x30 | `u8` | `random_allowed` | 0x10 |
| 0x31 | `u8` | `min_lv` | 0x90 |
| 0x32 | `u8` | `max_lv` | 0x24 |
| 0x33 | `bool` | `tt_inherit_base` | 0x19 |
| 0x34 | `u8` | `random_mode` | 0xBE |
| 0x35 | padding / unknown (3 bytes) |  |  |
| 0x38 | `u32` | `limit3_id` | 0x0EBDB832 |
| 0x3C | see `read_limit_params` | `limit3_params` |  |
| 0x40 | `u8` | `range_shape` | 0x5C |
| 0x41 | `bool` | `target_either` | 0xA7 |
| 0x42 | `u8` | `distant_counter` | 0xDB |
| 0x43 | `i8` | `canto_range` | 0x41 |
| 0x44 | `u8` | `pathfinder_range` | 0xBE |
| 0x45 | `bool` | `arcane_weapon` | 0xAA |
| 0x46 | `bool` | `unknown1` | 0x01 |
| 0x47 | `bool` | `seers_snare_avail` | 0x3D |

## `EFFECT_FIELDS_0710`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `timing_id` | 0x9C776648 |
| 0x04 | `u32` | `ability_id` | 0x72B07325 |
| 0x08 | `u32` | `limit1_id` | 0x0EBDB832 |
| 0x0C | see `read_limit_params` | `limit1_params` |  |
| 0x10 | `u32` | `limit2_id` | 0x0EBDB832 |
| 0x14 | see `read_limit_params` | `limit2_params` |  |
| 0x18 | `u32` | `target_wep` | 0x409FC9D7 |
| 0x1C | `u32` | `target_mov` | 0x6C64D122 |
| 0x20 | ID string pointer | `passive_next` |  |
| 0x28 | timestamp (int64) | `timestamp` | 0xED3F39F93BFE9F51 |
| 0x30 | `u8` | `random_allowed` | 0x10 |
| 0x31 | `u8` | `min_lv` | 0x90 |
| 0x32 | `u8` | `max_lv` | 0x24 |
| 0x33 | `bool` | `tt_inherit_base` | 0x19 |
| 0x34 | `u8` | `random_mode` | 0xBE |
| 0x35 | padding / unknown (3 bytes) |  |  |
| 0x38 | `u32` | `limit3_id` | 0x0EBDB832 |
| 0x3C | see `read_limit_params` | `limit3_params` |  |
| 0x40 | `u8` | `range_shape` | 0x5C |
| 0x41 | `bool` | `target_either` | 0xA7 |
| 0x42 | `u8` | `distant_counter` | 0xDB |
| 0x43 | `i8` | `canto_range` | 0x41 |
| 0x44 | `u8` | `pathfinder_range` | 0xBE |
| 0x45 | `bool` | `arcane_weapon` | 0xAA |
| 0x46 | `bool` | `unknown1` | 0x00 |
| 0x47 | `bool` | `seers_snare_avail` | 0x3D |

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

## `STATS_FIELDS_0700`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `stats_tuple` | `stats` |  |
| 0x10 | `stats_tuple` | `class_params` |  |
| 0x20 | `stats_tuple` | `combat_buffs` |  |
| 0x30 | `stats_tuple` | `skill_params` |  |
| 0x40 | `stats_tuple` | `skill_params2` |  |
| 0x50 | `stats_tuple` | `refine_stats` |  |
