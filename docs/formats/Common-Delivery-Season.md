# Common-Delivery-Season

Files: `files/assets/Common/Delivery/Season.bin.lz`, dumped by `DeliverySeason`.

Weekly seasons (`Delivery/Season.bin`): a count followed by the season entries, with no pointer.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | timestamp (int64) | `start` | 0x98EF923C4DA119B2 |
| 0x08 | timestamp (int64) | `finish` | 0xFB92ACA910E668EC |
| 0x10 | see `read_pair` | `["seasons", 4208989008]` |  |
| ? | see `read_pair` | `["_unknown1", 1841322557]` |  |
| ? | see `read_pair` | `["aether_seasons", 3357085349]` |  |
