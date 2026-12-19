# Common-SRPG-SkillAbility

Files: `files/assets/Common/SRPG/SkillAbility/*.bin.lz`, dumped by `SkillAbility`.

Skill effects (`skill_ability`): hashed effect names and their internal ids.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | `u32` | `value` | 0xA407EF30 |
| 0x0C | padding / unknown (4 bytes) |  |  |
