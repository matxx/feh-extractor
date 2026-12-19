# Common-MusicShop-ProductMusic

Files: `files/assets/Common/MusicShop/ProductMusic/*.bin.lz`, dumped by `MusicShopProductMusic`.

Concert Hall music (`Common/MusicShop/ProductMusic/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `reward_id` |  |
| 0x10 | see `read_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x9B2E2FEA |
| ? | `u32` | `id_num` | 0xADD38491 |
| ? | `u32` | `game` | 0xA8B4FB56 |
| ? | `i32` | `cost` | 0x4876D710 |
