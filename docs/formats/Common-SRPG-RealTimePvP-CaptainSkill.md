# Common-SRPG-RealTimePvP-CaptainSkill

Files: `files/assets/Common/SRPG/RealTimePvP/CaptainSkill/*.bin.lz`, dumped by `CaptainSkill`.

Captain skills of Summoner Duels. This format is not in HertzDevil's dumps: the field names are ours, checked
against the English descriptions of the 28 skills of 11.0 (the entry 無し is the empty one).

- The name and the description are the messages `MID_REALTIME_PVP_SKILL_<id_tag>` and
  `MID_REALTIME_PVP_SKILL_H_<id_tag>`.
- `icon_id`: position on the `Common/UI/RealTimePvP/Skill_Captain<n>.png` sheets, which have the same grid as
  the `Skill_Passive<n>.png` ones.
- `effects`: always 2, the unused ones have an `effect_id` of 0.
  - `skill_params`: their meaning depends on `effect_id`, e.g. stats for 10 (stats during combat), the id of
    the status in `hp` for 6 (bonus granted).
  - `turns`: bit field of the turns when the effect happens, the bit `n` for the turn `n` (60: turns 2 to 5,
    20: turns 2 and 4), -1 when it does not depend on the turn.
  - `effect_id`: kind of effect, numbered apart from the `ability_id` of the skills.
  - `target`: 0: captain or not set, 1: captain and allies, 2: allies, 3: foes, 4: foes around the captain and
    the other unit of an Assist skill. Rallying Cry has 0 with a `range` of 2, but also reaches the allies.
  - `range_shape`: 2: cardinal directions, 0: otherwise.
  - `range`: distance from the captain, in spaces.
  - `unknown1`: 2 or 3 on some effects aimed at several units, 0 on those aimed at none, 1 on the others.
  - `unknown2`: set on the Pathfinder of Eminence and the scoring of Turmoil.
  - `unknown3`: set on Heavy Burden only.
- `unknown1`: 2 on Erosion and Effulgence, 0 on the others.

## `EFFECT_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `stats_tuple` | `skill_params` |  |
| 0x10 | `i32` | `turns` | 0xD5B40BF1 |
| 0x14 | `u16` | `effect_id` | 0xCC79 |
| 0x16 | `u8` | `unknown1` | 0xE0 |
| 0x17 | `u8` | `target` | 0xA6 |
| 0x18 | `u8` | `range_shape` | 0x2B |
| 0x19 | `u8` | `range` | 0x66 |
| 0x1A | `u8` | `unknown2` | 0x27 |
| 0x1B | `u8` | `unknown3` | 0xCB |
| 0x1C | padding / unknown (4 bytes) |  |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_effects` | `effects` |  |
| 0x48 | `u32` | `id_num` | 0x54DC7C40 |
| 0x4C | `u32` | `unknown1` | 0xC3D1B4BF |
| 0x50 | `u32` | `icon_id` | 0x7B344922 |
| 0x54 | padding / unknown (4 bytes) |  |  |
