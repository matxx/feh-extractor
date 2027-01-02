# FEH Extractor

Extract the data of [Fire Emblem Heroes](https://fire-emblem-heroes.com/) (FEH) from its game files and export it
as JSON files, along with the images (unit portraits, skill icons...) needed by the consumers of that data.

## Goal

Rebuild what [HertzDevil/feh-assets-json](https://github.com/HertzDevil/feh-assets-json) provides: a JSON dump of
the game assets, one file per asset file, mirroring the asset tree (`files/assets/Common/SRPG/Person/v0709a_wind.json`
...). HertzDevil's extraction code is not public, and the repo has not been updated since October 2023 (version
7.9), so the newer game mechanics have no schema there.

The data then feeds the other projects:

- [feh-data](https://github.com/matxx/feh-data): JSON files served through S3 + CloudFront
- [feh-peeler](https://github.com/matxx/feh-peeler): the [feh-peeler.com](https://feh-peeler.com) website

### Output layers

1. **Raw layer**: a lossless, field-by-field dump of the binary structures. It follows HertzDevil's schemas where
   they exist (for compatibility and comparison) and extends them for the structures added since 7.9.
   It is easy to diff between versions.
2. **Normalized layer**: the raw files merged across updates, with enums decoded (`weapon_type: 10` → a name),
   empty skill slots dropped and texts localized, ready for `feh-data`/`feh-peeler`.

## Sources

### Game files

| What | Folder | Notes |
| --- | --- | --- |
| Files shipped with the app | `base.apk/assets/` | Inside the APK |
| Downloaded data | `files/assets/` | After the install, the app downloads most of its data (~7.9 GB in 10.9) |

Asset tree (`files/assets/`):

- `Common/`: language-independent data
  - `SRPG/Person/*.bin.lz`: heroes, `SRPG/Enemy/`: enemies, `SRPG/Skill/`: skills, `SRPGMap/`: maps...
  - `Face/<face_folder>/`: unit portraits (`Face.png`, `Face_FC.png`, `BtlFace.png`, `BtlFace_BU.png`...);
    `face_folder` comes from the hero or enemy data, `Face/<face_folder>EX01/` holds the Resplendent portraits
  - `Unit/<unit_folder>/`: map sprites; `unit_folder` comes from the hero or enemy data
  - `UI/Skill_Passive1.png` … `Skill_Passive17.png`: skill icon sprite sheets
  - some folders have obfuscated names (`W7hP8wOezxH`, `kJl2iE_x93`...): still to be explored
- `USEN/`, `EUFR/`, `JPJA/`...: localized messages (`Message/`), one folder per language
- `SnZ77WFq/`, `V9GiILGz/`: obfuscated folders, still to be explored

Images use a `.png` extension but are WebP files.

### File format

`.bin.lz` files are XOR-encrypted, and usually LZ11-compressed (header byte `0x17`; `0x04` is encryption only).
They are opened with [HertzDevil/feh-bin](https://github.com/HertzDevil/feh-bin) (`Feh::Bin`), see
`FehExtractor::Tool::Decompresser`. Once decompressed, a file is a 0x20-byte header, a body, a pointer table and a
string table; most fields are XOR-obfuscated with per-field keys.

### Prior work

- [pival13/FehWikiBot](https://github.com/pival13/FehWikiBot) (Python, use the latest `dev` branch): the scripts
  that create/update the pages of the [FEH Wiki](https://feheroes.fandom.com/wiki/) from the game assets. Its
  readers know the layout of every binary structure: this is the main reference, and the readers of this repo are
  a Ruby port of them (decompression through `feh-bin`).
- [Cass07/FEHDataExtractor](https://github.com/Cass07/FEHDataExtractor) (C#, Windows Forms): another extractor,
  updated until version 9.0 (March 2025). It reads fewer structures (heroes, enemies, skills, refines, seals, captain
  skills, maps, quests, TT, FB, GC...) and its unknown fields are mostly unknown here too, but its field names are a
  second opinion: `bin/xref_names` compares them with the fields of this repo.
- [HertzDevil/feh-assets-json](https://github.com/HertzDevil/feh-assets-json): the target JSON schemas.
- Reverse engineering notes:
  - [User:HertzDevil](https://feheroes.fandom.com/wiki/User:HertzDevil)
  - [User:Pival13](https://feheroes.fandom.com/wiki/User:Pival13)
  - [User:RainThunder0](https://feheroes.fandom.com/wiki/User:RainThunder0?profile=no) (third wiki admin, has a bot
    but nothing public: [RainThunder](https://github.com/RainThunder?tab=repositories))

## Images

- **Units**: portraits are in `Common/Face/<face_folder>/`. They are not in any sprite sheet, so they must be
  converted (WebP → the format the website needs) and uploaded somewhere, most likely the S3 bucket + CloudFront
  already used by `feh-data`.
- **Skills**: no upload per skill is needed: `feh-peeler` reads the `Common/UI/Skill_Passive<n>.png` sprite sheets
  and only needs the `icon_id` of each skill. The sheets have no `.plist`, so their layout is documented here and in
  `FehExtractor::Skills::IconSheet`:
  - every sheet is 1024×1024 and holds a 13×13 grid of 76×76 icons, from the top left corner (the last 36 px of
    each side are empty), so 169 icons per sheet;
  - icons are numbered left to right, top to bottom, sheet after sheet: `sheet = icon_id / 169 + 1`,
    `x = (icon_id % 169) % 13 * 76`, `y = (icon_id % 169) / 13 * 76`;
  - 17 sheets in 10.9, 18 in 11.0.
- **Captain skills** (Summoner Duels): same grid and numbering, on the `Common/UI/RealTimePvP/Skill_Captain<n>.png`
  sheets (1 sheet in 11.0), with the `icon_id` of `Common/SRPG/RealTimePvP/CaptainSkill/`.

### Asset quality

The app offers 3 quality levels for its downloaded assets. Only images, sounds and videos change, plus the
`.bin.lz` files of the obfuscated `Common/` folders (`jdbBK8U3mTb`, `nyQbIm8G1Om`, `kJl2iE_x93`, `W7hP8wOezxH`,
595 files in 11.0): they are encrypted but not LZ11-compressed, 5 to 9 times bigger in the high quality, and
probably hold images. All the other `.bin.lz` files (`SRPG/`, `SRPGMap/`, messages...) are identical in every
quality.

In the low quality, portraits are half size (800×960 instead of 1600×1920) and the sprite sheets keep their size
but are heavily compressed. Extracting the data works with any quality; images must only be uploaded from the high
quality.

## Setup

- Ruby 3.4.1 (`bundle install`)
- Environment variables, or a `.env` file loaded by the `bin/` scripts (see `.env.example`):

| Variable | Description |
| --- | --- |
| `FEH_ASSETS_ROOT` | Folder holding `files/assets/` (the data folder of the app) |
| `FEH_APK_ROOT` | Extracted APK: folder holding `base.apk/assets/` (APK bundle) or `assets/` (single APK) |
| `S3_REGION`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_BUCKET_NAME` | Bucket of the images (`bin/upload_images` only) |
| `UPLOAD_ALL` | `true` to upload all the images, even those already uploaded (`bin/upload_images` only) |

## Usage

```sh
bin/dump "$FEH_ASSETS_ROOT/files/assets/Common/SRPG/Person/v1009a_color.bin.lz"
bin/export
bin/export_assets_json path/to/feh-assets-json
bin/apply_updates path/to/feh-assets-json path/to/archives v1100c v1101a
bin/xref_names path/to/FehWikiBot path/to/FEHDataExtractor
bin/upload_images --dry-run high path/to/feh-assets-json path/to/high
```

`bin/upload_images` uploads the images of feh-peeler to S3 under `assets/<quality>/`, in the folders of the app
(`assets/high/Common/Face/ch17_41_Cornelia_F_Normal/BtlFace_D.png`): the thumbnail and the 4 arts of each hero and
resplendent outfit, and the sprite sheets without `.plist`: the `Skill_Passive` ones of the skill icons,
the `Skill_Captain` ones of the captain skills, `Icon_Weapon_Bonus` and `Summon_Rarity` (the sheets with a `.plist` are bundled in feh-peeler). Files missing from the data folder are searched in the APK
(`FEH_APK_ROOT`): a few arts (`Face.png`) ship only there. Files already uploaded unchanged are skipped,
unless `UPLOAD_ALL=true` (to change their headers); `--dry-run` only lists what would be uploaded. The content type is
the one of the content: most images of the game are WebP files named `.png`.

`bin/dump` prints the parsed content of one asset file. `bin/export` writes the exports in `out/` (not versioned):

| File | Content |
| --- | --- |
| `skills.json` | Every skill: `id` (`SID_...`, the id used by feh-data) and `icon_id` (its icon on the `Skill_Passive<n>.png` sheets) |

`bin/export_assets_json` writes the raw JSON dumps in the layout of
[HertzDevil/feh-assets-json](https://github.com/HertzDevil/feh-assets-json), under `files/assets/` of the given folder
(same paths as the assets, `.json` instead of `.bin.lz`): the messages of `files/assets/` and `base.apk/assets/`, and
every `Common/` file with a format in `Exports::AssetsJson`. Each format keeps the field order and raw enum values of
his dumps (last made with version 7.9) and most of his field names; fields added since then are appended with new
names, and the few fields renamed here (`keep_team`, `passive_filter_mode`, `face_folder`, `unit_folder`) are noted
in the comment of each format class. Only the latest layouts of the game files are read.

`bin/apply_updates` applies update archives (the files added or changed by each update, and its `CHANGELOG.TXT` for
the deleted ones) to a feh-assets-json repository: one commit per update, a file being deleted with the update that
deletes it, and one branch per book. Book 11 starts from a full `bin/export_assets_json` of the game; the history of
books 7 to 10, rebuilt from HertzDevil's last commit with the layouts of the older versions, is kept in the
`rebuild-books-7-10` tag of this repository.

`bin/xref_names` lists the fields still named `unknown*`, `_unknown*` or `_int*` in this repo that another extractor
(Ruby, Python or C# source folder) names: fields are matched by their XOR key, which is the same in every extractor
(see `Tool::KeyXref`). The matches are only hints to check against the data: the other extractor may have misread the
field or guessed its name.

```ruby
require_relative 'lib/feh_extractor'

FehExtractor::Readers::Units::HeroReader.from_assets('v1009a_color').object
FehExtractor::Tool::Decompresser.decompress(File.binread(path)) # raw decompressed bytes
```

| Module | Content |
| --- | --- |
| `Tool` | Decompression, enum tables (`Globals`), time helpers (`Misc`), XOR key cross-reference with other extractors (`KeyXref`) |
| `Readers` | Base readers (`Reader`, `IReader`), then one reader per kind of `.bin.lz` file, in `lib/feh_extractor/readers/` |
| `Readers::Lang` | Messages |
| `Readers::Units` | Heroes, enemies, resplendent heroes |
| `Readers::Skills` | Skills, refines, seals, captain skills, skill abilities/limits/timings |
| `Readers::Stages` | Maps, terrains, story, chain challenges, tactics drills, heroic ordeals... |
| `Readers::Events` | TT, VG, FB, HoF, MS, PoL, HJ, SD, BW, SS, AAB, UW, YTS, DG |
| `Readers::Others` | Accessories, structures, consumables, focuses, sounds, combat manuals |
| `Readers::Utility` | Rewards |
| `Skills` | Skill icon positions on the sprite sheets (`IconSheet`) |
| `Exports` | The exports written by `bin/export` |
| `Exports::AssetsJson` | The formats written by `bin/export_assets_json` (`Base`, `Exporter`, one class per format), the update archives and their application (`Archive`, `Replay`) and the docs generator (`Docs`) |

A reader reads every `.bin.lz` file of its `base_path` folder, or only those matching its `file_pattern`
(`TerrainReader` reads only `Common/SRPG/Terrain.bin.lz`).

## Development

- Style: [Ruby Style Guide](https://rubystyle.guide/), enforced by RuboCop (`bundle exec rubocop`). The
  configuration keeps RuboCop's defaults; `.rubocop_todo.yml` lists the offenses of the copied readers (long
  parsing methods mirroring the binary layouts), to be removed one by one.
- Tests: `bundle exec rspec`. Specs reading the game files are skipped when `FEH_ASSETS_ROOT` is not set.
- Indentation and newlines: `.editorconfig`.
- Documentation: `docs/` holds the reverse-engineering notes, published as the wiki of the repository by the `wiki`
  workflow on each push to `main` that changes it. `Home.md`, `File-format.md` and `Data-types.md` are written by
  hand; `bin/docs` generates `docs/formats/` (one page per `Exports::AssetsJson` format: field offsets, types, JSON names and
  XOR keys, plus the comment of the class) and `_Sidebar.md`. Run it after changing a format.

## Roadmap

1. Readers ported from FehWikiBot, decompression through `feh-bin` (identical output on the 13,722 `.bin.lz`
   files of 10.9).
2. Raw JSON export, aligned on HertzDevil's schemas; schemas for the structures added since 7.9.
3. Normalized export for `feh-data`.
4. Images: unit portraits upload to S3, skill icon coordinates on the sprite sheets.
5. Update to 11.0 and diff between versions.
