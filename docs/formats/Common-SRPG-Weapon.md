# Common-SRPG-Weapon

Files: `files/assets/Common/SRPG/Weapon.bin.lz`, dumped by `SrpgWeapon`.

Weapon classes (`weapon_class_definition`) of `Common/SRPG/Weapon`.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_sprite_base` | `sprite_base` |  |
| ? | ID string pointer | `base_weapon` |  |
| ? | `u32` | `index` | 0x90D3410C |
| ? | `u8` | `color` | 0x2C |
| ? | `u8` | `range` | 0x8B |
| ? | `u8` | `_unknown1` | 0xD0 |
| ? | `u8` | `sort_id` | 0x13 |
| ? | `u8` | `equip_group` | 0xB7 |
| ? | `bool` | `res_damage` | 0x07 |
| ? | `bool` | `is_staff` | 0x78 |
| ? | `bool` | `is_dagger` | 0xD7 |
| ? | `bool` | `is_breath` | 0x11 |
| ? | `bool` | `is_beast` | 0xB0 |
| ? | padding / unknown (2 bytes) |  |  |
