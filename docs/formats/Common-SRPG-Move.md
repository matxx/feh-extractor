# Common-SRPG-Move

Files: `files/assets/Common/SRPG/Move.bin.lz`, dumped by `SrpgMove`.

Move types of `Common/SRPG/Move`, with their movement cost on each terrain (-1: impassable).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_move_cost` | `move_cost` |  |
| ? | `u32` | `index` | 0xD5025852 |
| ? | `u8` | `range` | 0x80 |
| ? | padding / unknown (3 bytes) |  |  |
