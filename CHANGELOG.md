## 1.1.3

- `dart format` (tall style, Dart 3.7+ formatter).
- Fix lints (`strict_top_level_inference`) and unresolved doc references.

- sdk: '>=3.13.0 <4.0.0'

- lints: ^6.1.0

## 1.1.2

- `StorageTarGzip`: detect Gzip by its magic bytes when decoding.
  - Fix plain (uncompressed) `.tar` templates being read as empty with `archive: ^4.6.0`,
    whose decoders no longer throw on non-Gzip data by default.
- `StorageZip` / `StorageTarGzip`: decode strictly (`verify: true, throwOnError: true`),
  so a damaged or truncated template throws instead of loading empty or partially.
- `StorageMemory`: fix infinite recursion reading a file added with a `List<int>` (non-`Uint8List`) content.
- `Template.version`: fixed to match the package version (was `1.0.0`).
- Tests: storage (memory/IO/compressed), template conversions and CLI `.tar` round-trip (coverage ~88% -> ~95%).

- args: ^2.7.0
- collection: ^1.19.1
- yaml: ^3.1.4
- async_extension: ^1.2.25
- archive: ^4.7.1

- test: ^1.33.0
- dependency_validator: ^5.1.0
- coverage: ^1.16.2

## 1.1.1

- Fix usage of `archive: ^4.0.4`.

- sdk: '>=3.6.0 <4.0.0'

- path: ^1.9.1
- args: ^2.6.0
- collection: ^1.19.0
- yaml: ^3.1.3
- yaml_writer: ^2.1.0
- async_extension: ^1.2.14
- archive: ^4.0.4

- lints: ^5.1.1
- test: ^1.25.15
- dependency_validator: ^5.0.2
- coverage: ^1.11.1

## 1.1.0

Dart 3.3.0 compatibility fixes.

- path: ^1.9.0
- args: ^2.4.2
- collection: ^1.18.0
- yaml: ^3.1.2
- yaml_writer: ^2.0.0
- async_extension: ^1.2.5
- archive: ^3.4.10

- lints: ^3.0.0
  - lint fixes. 
- test: ^1.25.2
- dependency_validator: ^3.2.3
- coverage: ^1.7.2

## 1.0.2

- Library `project_template_cli`:
  - CLI Command classes can be used in other projects now
- Improved CLI tests.
- Added `template-example.json` and `template-example.yaml`.
- `README.md`: added template format description and CLI Library usage.

## 1.0.1

- Added `StorageCompressed`:
  - Zip: StorageZip
  - Tar+Gzip: StorageTarGzip
- CLI:
  - Added support for `.zìp`, `.tar.gz` and `.tar` files. 
- Improved `README.md` CLI commands description.
- archive: ^3.1.2

## 1.0.0

- CLI support.
  - create, info, prepare. 
- Template files support (YAML and JSON).
- Template manifest support.
- Initial version.
