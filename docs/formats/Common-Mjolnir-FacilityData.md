# Common-Mjolnir-FacilityData

Files: `files/assets/Common/Mjolnir/FacilityData/*.bin.lz`, dumped by `MjolnirFacilityData`.

Mjölnir's Strike structures (`Common/Mjolnir/FacilityData/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `sprite` |  |
| 0x10 | ID string pointer | `broken_sprite` |  |
| 0x18 | padding / unknown (8 bytes) |  |  |
| 0x20 | ID string pointer | `next_mechanism` |  |
| 0x28 | ID string pointer | `prerequisite` |  |
| 0x30 | padding / unknown (16 bytes) |  |  |
| 0x40 | `u32` | `sort_id` | 0x11AA9910 |
| 0x44 | `u32` | `sort_id2` | 0x32514647 |
| 0x48 | `u32` | `unknown4` | 0xE24A118C |
| 0x4C | `u32` | `unknown5` | 0x4A13CF66 |
| 0x50 | `u32` | `unknown6` | 0x7856DAE3 |
| 0x54 | `u32` | `level` | 0xC54D1C6E |
| 0x58 | `u32` | `cost` | 0x85DA15BC |
| 0x5C | padding / unknown (8 bytes) |  |  |
| 0x64 | `u32` | `a0` | 0x69C452D9 |
| 0x68 | `u32` | `unknown9` | 0x743AF47C |
| 0x6C | `u32` | `range` | 0x084CA17F |
| 0x70 | `u8` | `unknown10` | 0x56 |
| 0x71 | `u8` | `unknown11` | 0x70 |
| 0x72 | `i8` | `unknown12` | 0x4E |
| 0x73 | `u8` | `unknown13` | 0x85 |
| 0x74 | `u8` | `turns` | 0x2D |
| 0x75 | `bool` | `unknown14` | 0x62 |
| 0x76 | `bool` | `unknown15` | 0x2A |
| 0x77 | `bool` | `unknown16` | 0x7C |
| 0x78 | `bool` | `is_gateway` | 0x39 |
| 0x79 | `bool` | `is_base` | 0xA6 |
| 0x7A | `bool` | `is_summoner1` | 0x1C |
| 0x7B | `bool` | `is_summoner2` | 0x1C |
| 0x7C | `bool` | `is_summoner3` | 0x1C |
| 0x7D | `bool` | `is_summoner4` | 0x1C |
| 0x7E | padding / unknown (2 bytes) |  |  |
