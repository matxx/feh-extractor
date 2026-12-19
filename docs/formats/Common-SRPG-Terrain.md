# Common-SRPG-Terrain

Files: `files/assets/Common/SRPG/Terrain.bin.lz`, dumped by `SrpgTerrain`.

Terrains (`terrain_definition`) of `Common/SRPG/Terrain`.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `index` | 0xDAE0A1AB |
| 0x04 | `i32` | `base_terrain` | 0x6FD07DD2 |
| 0x08 | `i32` | `foe_base_terrain` | 0x6FD07DD2 |
| 0x0C | `i8` | `side` | 0x21 |
| 0x0D | `u8` | `terrain_group` | 0xCB |
| 0x0E | `bool` | `inaccessible` | 0x16 |
| 0x0F | `u8` | `hp` | 0xBA |
| 0x10 | `bool` | `is_wall` | 0xA8 |
| 0x11 | `bool` | `is_liquid` | 0x7C |
| 0x12 | `bool` | `is_bridge` | 0x08 |
| 0x13 | `bool` | `is_trench` | 0x30 |
| 0x14 | `bool` | `is_fortress` | 0xDA |
| 0x15 | `bool` | `is_rd_terrain` | 0xCD |
| 0x16 | `bool` | `unknown1` | 0xE2 |
| 0x17 | `u8` | `mit_mod` | 0xAA |
| 0x18 | `u8` | `regen_hp` | 0x7D |
| 0x19 | padding / unknown (7 bytes) |  |  |
