# File format

Game data lives in `files/assets/` (downloaded by the app) and `base.apk/assets/` (shipped in the APK). Data files
end in `.bin.lz`; message files have the same structure.

## Encryption and compression

The first byte tells the kind of file:

| Byte 0 | Kind |
| --- | --- |
| `0x17` | XOR-encrypted LZ11 archive |
| `0x04` | XOR-encrypted, not compressed |

Bytes 1 to 3 hold a 24-bit seed (the decompressed size for `0x04` files). The XOR key is the 4 bytes of
`0x8083 * seed` (little-endian); each 4-byte block is XORed with the key, then the key is XORed with the decrypted
block. For `0x17` files, the result is an LZ11 stream (byte `0x11`). The `feh-bin` gem does both steps.

## Layout after decompression

| Offset | Size | Content |
| --- | --- | --- |
| `0x00` | `0x20` | Header |
| `0x20` | body size | Body: the data, addressed from its own start |
| | 8 × pointer count | Pointer table |
| | 8 × string count | String table |
| | | Strings of the string table |

Header fields (little-endian `u32`):

| Offset | Content |
| --- | --- |
| `0x00` | File size |
| `0x04` | Body size |
| `0x08` | Pointer count |
| `0x0C` | String table count |

All offsets below are relative to the start of the body.

- **Pointer table**: the offsets of every pointer in the body. The game uses it to relocate pointers; readers only
  need it to tell a pointer from a number.
- **String table**: pairs of (offset in the body, offset in the strings) for the few files whose identifiers are
  stored outside the body.

## Body

The body starts with the root, most often a pointer to a list and the item count:

| Offset | Type | Content |
| --- | --- | --- |
| `0x00` | pointer | List of records |
| `0x08` | `u64` | Record count, XOR with a key specific to the format |

Records are fixed-size structures. Variable-size data (strings, nested lists, reward payloads) are behind pointers
(`u64` offsets in the body; `0` is null). Each format page lists the fields of its records.

## Message files

`files/assets/<LANG>/Message/` and `base.apk/assets/<LANG>/Message/` hold the texts, one folder per language
(`USEN`, `EUFR`, `JPJA`…). The body is a count (`u64`) followed by `(key, value)` pairs of string pointers, both
encrypted with the message cipher (see [[Data types|Data-types]]).
