# FEH Extractor

Reverse-engineering notes on the data files of Fire Emblem Heroes, and the reference of the JSON dumps written by
`bin/export_assets_json` (same layout as HertzDevil's feh-assets-json).

## Pages

- [[File format|File-format]]: how a `.bin.lz` file is encrypted, compressed and laid out.
- [[Data types|Data-types]]: the encodings shared by every format (strings, integers, stats, dates, rewards).
- One page per format (see the sidebar), named after the folder of its files: `Common-SRPG-Person` documents
  `files/assets/Common/SRPG/Person/*.bin.lz`.

## Reading a format page

Each format page is generated from the code by `bin/docs`, so it never drifts from what the exporter does:

- **Files**: the folder (and file name filter) of the format, and the class that dumps it.
- **Notes**: the reverse-engineering notes of the class: older layouts, fields left out, open questions.
- **Tables**: one per field list of the class (`FIELDS`, or older layouts such as `FIELDS_0700`), in file order:
  - **Offset** from the start of the record. `?` follows a field whose size depends on its content.
  - **Type**: see [[Data types|Data-types]]. "see `read_x`" means a custom reader method in the class.
  - **JSON field**: the key written in the dump.
  - **XOR key** applied to the raw value. Empty means no XOR.

## Versions

Files are named after the update that added them (`v0700a_vana`, `v1100b_winter`): `vMMmmp_name`, with the major
version (book), the minor version and the update letter. Layouts that changed over time are switched on that version
(`Exports::AssetsJson.before?('0710a')`), so archives of any update since 7.0 can be dumped.

The dumps of book 7 are compared with HertzDevil's own dumps, update by update: fields that he never dumped are left
out of these versions so the files stay identical, which makes his repository a test suite for this one.

## Updating these pages

Edit the hand-written pages (`Home.md`, `File-format.md`, `Data-types.md`) or the class comments, run `bin/docs`,
and push: the `wiki` workflow copies `docs/` to the wiki of the repository.
