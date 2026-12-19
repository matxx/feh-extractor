# Common-SkyCastle-FacilityData

Files: `files/assets/Common/SkyCastle/FacilityData/*.bin.lz`, dumped by `SkyCastleFacilityData`.

Aether Raids structures (`Common/SkyCastle/FacilityData/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `sprite` |  |
| 0x10 | ID string pointer | `broken_sprite` |  |
| 0x18 | padding / unknown (8 bytes) |  |  |
| 0x20 | ID string pointer | `next_structure` |  |
| 0x28 | ID string pointer | `prerequisite` |  |
| 0x30 | ID string pointer | `unknown6` |  |
| 0x38 | ID string pointer | `unknown9` |  |
| 0x40 | ID string pointer | `group_id` |  |
| 0x48 | ID string pointer | `cost_type` |  |
| 0x50 | ID string pointer | `resort_id` |  |
| 0x58 | `u32` | `unknown2` | 0xE8DEB197 |
| 0x5C | `i8` | `unknown29` | 0x6E |
| 0x5D | `i8` | `unknown30` | 0xC6 |
| 0x5E | padding / unknown (2 bytes) |  |  |
| 0x60 | `i32` | `unknown3` | 0xC10C8895 |
| 0x64 | `i32` | `unknown4` | 0xFD2EB2DC |
| 0x68 | `i32` | `unknown5` | 0xACF3CFB7 |
| 0x6C | `u32` | `terrain_id` | 0x94DD6C4A |
| 0x70 | `u32` | `unknown7` | 0x40608585 |
| 0x74 | `u32` | `unknown8` | 0xD5E4CF95 |
| 0x78 | `u32` | `level` | 0x2F49485D |
| 0x7C | `u32` | `cost` | 0x9A43DD98 |
| 0x80 | padding / unknown (4 bytes) |  |  |
| 0x84 | `u32` | `ar_tier` | 0x00F70B9F |
| 0x88 | `u32` | `move_type` | 0x51C7230F |
| 0x8C | `u32` | `a0` | 0x470C8300 |
| 0x90 | `u32` | `range` | 0xEBBB944C |
| 0x94 | `bool` | `is_offensive` | 0x61 |
| 0x95 | `u8` | `category` | 0x5D |
| 0x96 | `i8` | `unknown18` | 0x8D |
| 0x97 | `i8` | `unknown19` | 0xB2 |
| 0x98 | `u8` | `move_flags` | 0x5D |
| 0x99 | `u8` | `unknown21` | 0xA5 |
| 0x9A | `u8` | `unknown22` | 0xB5 |
| 0x9B | `u8` | `unknown23` | 0x29 |
| 0x9C | `u8` | `unknown24` | 0x68 |
| 0x9D | `u8` | `unknown25` | 0xE9 |
| 0x9E | `u8` | `unknown26` | 0x99 |
| 0x9F | `u8` | `unknown27` | 0x1F |
