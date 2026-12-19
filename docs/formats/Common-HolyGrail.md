# Common-HolyGrail

Files: `files/assets/Common/HolyGrail/*.bin.lz`, dumped by `HolyGrail`.

Heroic Grail heroes (`Common/HolyGrail/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | `u32` | `id_num` | 0x741992DD |
| 0x04 | `u32` | `max_count` | 0x4C126EEC |
| 0x08 | `u32` | `payload_size` | 0xFD8AFA10 |
| 0x0C | padding / unknown (4 bytes) |  |  |
| 0x10 | see `read_costs` | `costs` |  |
| ? | see `read_reward` | `reward` |  |
