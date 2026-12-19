# Common-SRPG-SkillTiming

Files: `files/assets/Common/SRPG/SkillTiming/*.bin.lz`, dumped by `SkillTiming`.

Skill activation timings (`skill_timing`): hashed timing names and their internal ids.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | `u32` | `value` | 0xD03373D7 |
| 0x0C | padding / unknown (4 bytes) |  |  |
