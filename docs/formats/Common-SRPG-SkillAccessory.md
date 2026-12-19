# Common-SRPG-SkillAccessory

Files: `files/assets/Common/SRPG/SkillAccessory/*.bin.lz`, dumped by `SkillAccessory`.

Sacred Seals (`sacred_seal_definition`): upgrade chain and forging costs.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `next_seal` |  |
| 0x10 | ID string pointer | `prev_seal` |  |
| 0x18 | `u16` | `ss_coin` | 0xC540 |
| 0x1A | `u16` | `ss_badge_type` | 0xD50F |
| 0x1C | `u16` | `ss_badge` | 0x8CEC |
| 0x1E | `u16` | `ss_great_badge` | 0xCCFF |
