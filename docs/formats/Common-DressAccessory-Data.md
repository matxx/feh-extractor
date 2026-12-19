# Common-DressAccessory-Data

Files: `files/assets/Common/DressAccessory/Data/*.bin.lz`, dumped by `DressAccessoryData`.

Accessories (`Common/DressAccessory/Data/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `sprite` |  |
| 0x10 | `u32` | `id_num` | 0xF765AD9C |
| 0x14 | `u32` | `sort_id` | 0x0159B21D |
| 0x18 | `u8` | `acc_type` | 0xF6 |
| 0x19 | padding / unknown (2 bytes) |  |  |
| 0x1B | `bool` | `summoner` | 0xF6 |
| 0x1C | padding / unknown (4 bytes) |  |  |

## `FIELDS_0700`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `sprite` |  |
| 0x10 | `u32` | `id_num` | 0xF765AD9C |
| 0x14 | `u32` | `sort_id` | 0x0159B21D |
| 0x18 | `u8` | `acc_type` | 0xF6 |
| 0x19 | `bool` | `summoner` | 0xF6 |
| 0x1A | padding / unknown (6 bytes) |  |  |
