# Common-SRPG-SkillLimit

Files: `files/assets/Common/SRPG/SkillLimit/*.bin.lz`, dumped by `SkillLimit`.

Skill conditions (`skill_limit`): hashed condition names and their internal ids.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | `u32` | `value` | 0xD634AE66 |
| 0x0C | padding / unknown (4 bytes) |  |  |
