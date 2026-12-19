# Common-SkyCastle-HolidayEventData-Dish

Files: `files/assets/Common/SkyCastle/HolidayEventData/Dish/*.bin.lz`, dumped by `SkyCastleDish`.

Dishes of the Rest & Relaxation cooking event (`Common/SkyCastle/HolidayEventData/Dish/`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_ingredients` | `ingredients` |  |
| ? | `u32` | `id_num` | 0x42547FD3 |
| ? | `u32` | `ingredient_count` | 0x18F0D343 |
