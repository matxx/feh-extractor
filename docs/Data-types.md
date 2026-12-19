# Data types

All integers are little-endian. Most fields are XORed with a constant key, given in the format tables: the stored
value is `value ^ key`, applied to the raw bytes, before sign conversion.

## Integers

| Type | Size | Notes |
| --- | --- | --- |
| `u8`, `i8` | 1 | |
| `u16`, `i16` | 2 | |
| `u32`, `i32` | 4 | |
| `u64`, `i64` | 8 | |
| `bool` | 1 | A `u8`, true when not 0 after XOR |

Enums (weapon type, move type, item kind…) are dumped as their raw number.

## Strings

A string field is a pointer (8 bytes) to a NUL-terminated string in the body; a null pointer gives `null`.

- **ID strings** (`PID_…`, `SID_…`, file names) are XORed byte by byte with a 34-byte cipher that repeats. A byte that
  would decrypt to NUL is kept as is (the string ends on a raw NUL byte).
- **Messages** use a second cipher of 58 bytes with the same rules.

Both ciphers are in `Readers::Reader::DEFAULT_XOR` and `Readers::Lang::MessageReader::XOR`.

A field whose type says "N-byte cipher" is a string with that cipher.

## Dates

A date is an `i64` Unix timestamp (seconds), XORed with its key. A value of `-1` (all bits set), or raw bytes that
are all 0, mean no date and give `null`. Dumps write dates in ISO 8601, in UTC: `"2026-01-10T07:00:00Z"`.

## Stats

`stats` is a 16-byte block of five `i16`: HP, Atk, Spd, Def, Res, then 6 bytes of padding.

| Offset | Field | XOR key |
| --- | --- | --- |
| `0x00` | `hp` | `0xD632` |
| `0x02` | `atk` | `0x14A0` |
| `0x04` | `spd` | `0xA55E` |
| `0x06` | `def` | `0x8566` |
| `0x08` | `res` | `0xAEE5` |
| `0x0A` | padding | |

## Reward payloads

Rewards (shops, quests, login bonuses…) are a pointer to a payload and its size (`u32`, `0x48 + 0x10 × n`). The
payload is encrypted with AES-128-CTR; its last `0x18` bytes are a magic number followed by the 16-byte IV, and are not
encrypted. Once decrypted, it is a count (`u8`) of entries, each starting with an item kind (`u8`) followed by the data
of that kind (an ID string, a count, a rarity…).

Dumps keep the payload as HertzDevil does (`payload_size` and the decoded entries); see `Exports::AssetsJson::RewardPayload`
for the known kinds.

## Fields that are not dumped

Some bytes are read but not written, to keep the dumps identical to HertzDevil's: padding, constants and fields he
never decoded. Each format page says which ones in its notes, for example `price_kind` in
[[Common-DressAccessory-ShopData]] (always 33, dumped from book 8).
