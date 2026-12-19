# Common-DressAccessory-PersonData

Files: `files/assets/Common/DressAccessory/PersonData/*.bin.lz`, dumped by `DressAccessoryPersonData`.

Accessory placement per hero (`Common/DressAccessory/PersonData/`). Like his dumps, `_unknown1` is only present
when not 0. Since 7.9: `_unknown2` (a byte, also only present when not 0, set for the Fafnir enemies of
Hel's Aether Raids maps).

Not dumped: the second list of the file header (per hero and accessory placement overrides, 0x20 bytes each:
hero id, accessory id, then 4 XORed 32-bit values whose keys are unknown).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `person` |  |
| 0x08 | `bool` | `allow_mask` | 0xD2 |
| 0x09 | `bool` | `allow_hat` | 0xCE |
| 0x0A | `bool` | `allow_hair` | 0xDA |
| 0x0B | `bool` | `allow_tiara` | 0x86 |
| 0x0C | padding / unknown (4 bytes) |  |  |
| 0x10 | `i32` | `mask_dx` | 0x66DD817B |
| 0x14 | `i32` | `mask_dy` | 0x763B2633 |
| 0x18 | `i32` | `hat_dx` | 0x5E8DFE38 |
| 0x1C | `i32` | `hat_dy` | 0x1632115E |
| 0x20 | `i32` | `hair_dx` | 0xE9016570 |
| 0x24 | `i32` | `hair_dy` | 0x7C510244 |
| 0x28 | `i32` | `tiara_dx` | 0x182AB12B |
| 0x2C | `i32` | `tiara_dy` | 0x8C58300C |
| 0x30 | padding / unknown (8 bytes) |  |  |
| 0x38 | `i32` | `scale` | 0x0C66040B |
| 0x3C | padding / unknown (4 bytes) |  |  |

## `FIELDS_0700`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `person` |  |
| 0x08 | `bool` | `allow_mask` | 0xD2 |
| 0x09 | `bool` | `allow_hat` | 0xCE |
| 0x0A | `bool` | `allow_hair` | 0xDA |
| 0x0B | `bool` | `allow_tiara` | 0x86 |
| 0x0C | `i32` | `mask_dx` | 0x66DD817B |
| 0x10 | `i32` | `mask_dy` | 0x763B2633 |
| 0x14 | `i32` | `hat_dx` | 0x5E8DFE38 |
| 0x18 | `i32` | `hat_dy` | 0x1632115E |
| 0x1C | `i32` | `hair_dx` | 0xE9016570 |
| 0x20 | `i32` | `hair_dy` | 0x7C510244 |
| 0x24 | `i32` | `tiara_dx` | 0x182AB12B |
| 0x28 | `i32` | `tiara_dy` | 0x8C58300C |
| 0x2C | `i32` | `scale` | 0x0C66040B |
| 0x30 | padding / unknown (8 bytes) |  |  |
