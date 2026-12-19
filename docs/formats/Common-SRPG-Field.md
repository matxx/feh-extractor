# Common-SRPG-Field

Files: `files/assets/Common/SRPG/Field/*.bin.lz`, dumped by `Field`.

Field graphics (`field_gfx_definition`).

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `map_id` |  |
| 0x08 | see `read_gfx_resource` | `wall` |  |
| ? | see `read_gfx_resource` | `backdrop` |  |
| ? | see `read_overlays` | `overlay` |  |
| ? | ID string pointer | `anim` | 1-byte cipher |
