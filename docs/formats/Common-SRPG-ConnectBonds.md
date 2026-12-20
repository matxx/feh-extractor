# Common-SRPG-ConnectBonds

Files: `files/assets/Common/SRPG/ConnectBonds/*.bin.lz`, dumped by `ConnectBonds`.

Binding Worlds (`connect_bonds`). `unknown1` is a pointer to an undocumented struct, dumped as its offset in
the decompressed file (header included: pointer + 0x20) like HertzDevil did.

FehWikiBot reads the first byte after `start_units.heroes` as `lv` (XOR 0x7D), which gives 10 like `lv` here,
and leaves out the second one; like HertzDevil's dumps, these are `rarity` (XOR 0x72, 5) and `lv` (XOR 0x0A).

## `DAILY_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | see `read_daily_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0x33287F60 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | ID string pointer | `reward_id` |  |
| ? | padding / unknown (16 bytes) |  |  |

## `ENCLOSURE_FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | `u32` | `id_num` | 0x476A7493 |
| 0x0C | `u32` | `hp_factor` | 0xEB36D398 |
| 0x10 | `u32` | `version_min` | 0x74C67B3D |
| 0x14 | `u32` | `version_max` | 0x33F7264A |
| 0x18 | `u8` | `difficulty` | 0x53 |
| 0x19 | `u8` | `rarity` | 0x3B |
| 0x1A | `u8` | `lv` | 0x65 |
| 0x1B | `bool` | `generic_foes` | 0x1E |
| 0x1C | `bool` | `fixed_classes` | 0x30 |
| 0x1D | `bool` | `allow_refines` | 0xDB |
| 0x1E | `u8` | `ally_lv_min` | 0xC1 |
| 0x1F | `u8` | `ally_lv_max` | 0x10 |
| 0x20 | see `read_enclosure_reward` | `reward` |  |
| ? | `u32` | `payload_size` | 0xEB36D398 |
| ? | padding / unknown (4 bytes) |  |  |
| ? | see `read_suffixes` | `reward_id_suffix` |  |

## `FIELDS`

| Offset | Type | JSON field | XOR key |
| --- | --- | --- | --- |
| 0x00 | ID string pointer | `id_tag` |  |
| 0x08 | see `read_avail` | `avail` |  |
| ? | see `read_start_units` | `start_units` |  |
| ? | see `read_offset` | `unknown1` |  |
| ? | see `read_enclosures` | `enclosures` |  |
| ? | see `read_daily_bonuses` | `daily_bonuses` |  |
| ? | see `read_unknown2` | `unknown2` |  |
