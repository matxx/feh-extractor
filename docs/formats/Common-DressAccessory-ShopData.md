# Common-DressAccessory-ShopData

Files: `files/assets/Common/DressAccessory/ShopData/*.bin.lz`, dumped by `DressAccessoryShopData`.

Accessory shop of Rest & Relaxation (`Common/DressAccessory/ShopData/`).

`price_kind` (item kind of the price) is 33 (R&R Affinity) in every file from 7.0 to 11.0. HertzDevil never
dumped it: it is left out before v0800a so the book-7 dumps stay identical to his.

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | ID string pointer | `reward_id` |  |
| 0x10 | see `read_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x58B8C4C2 |
| ? | `u32` | `id_num` | 0x1C5214A0 |
| ? | `u32` | `price` | 0x975C6D07 |
| ? | see `read_price_kind` | `price_kind` |  |
