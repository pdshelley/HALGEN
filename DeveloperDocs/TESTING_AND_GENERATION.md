# Testing And Generation

Use this guide when you need exact commands for building, generating, testing, and inspecting HALGEN output.

## Helper Script

The preferred workflow is `generate.sh` from the repository root. It builds the CLI in Release and then runs it.

Generate the default representative chip, currently `ATmega328P`:

```bash
./generate.sh
```

Generate every bundled ATDF file:

```bash
./generate.sh --all
```

Generate into a temporary output directory:

```bash
./generate.sh --output /tmp/halgen-test
```

Generate every bundled chip into a temporary output directory:

```bash
./generate.sh --all --output /tmp/halgen-test
```

Show CLI help:

```bash
./generate.sh --help
```

## Direct CLI Build And Run

Build the CLI directly:

```bash
swift build -c release --product halgen
```

Run the built CLI:

```bash
.build/release/halgen [--all] [--output <path>]
```

Or build and run with SwiftPM:

```bash
swift run halgen --all --output /tmp/halgen-test
```

## ARM Generation

```bash
swift build -c release --product halgen
.build/release/halgen arm
.build/release/halgen arm --input svds/ATSAMD21E18A.svd --output /tmp/halgen-arm
```

## Tests

Run the full test suite:

```bash
swift test
```

Run the focused unit test class:

```bash
swift test --filter SwiftAVRGeneratorTests.SwiftAVRGeneratorTests
```

Run one focused unit test:

```bash
swift test --filter SwiftAVRGeneratorTests.SwiftAVRGeneratorTests/testExample
```

Run the unit tests followed by the AVR golden check:

```bash
Scripts/test.sh
```

`Scripts/golden.sh` compares the generated output with `Tests/Golden/AVR/`.
Use `Scripts/golden.sh --update` only to record an intentional output change.

`Scripts/golden-arm.sh` does the same for ARM output against `Tests/Golden/ARM/`
(`--update` records an intentional change). `Scripts/check-arm-compile.sh`
compiles the generated ARM output for `armv6m-none-none-eabi` with Embedded
Swift; point `SWIFTC` at a toolchain that includes the Embedded Swift standard
library (Xcode's Swift does not). `Scripts/test.sh` runs the unit tests, both
golden checks, and the ARM compile check.

## Inspecting Generated Output

After generation, inspect the generated files for the affected chip and these reports:

```text
Output/logs.json
Output/formatting-report.txt
```

When using `--output /tmp/halgen-test`, inspect:

```text
/tmp/halgen-test/logs.json
/tmp/halgen-test/formatting-report.txt
```

`logs.json` records missing supplemental documentation grouped by chip and peripheral. Unexpected new missing entries usually mean a generator started looking at new registers or bitfields that need aliases in `docs/general.json` or chip-specific entries in `docs/<Chip>.json`.

`formatting-report.txt` records diagnostics from generated Swift formatting. Formatting diagnostics should be reviewed before treating generated output as valid.

## Which Generation Command To Use

| Change type | Suggested verification |
| --- | --- |
| One peripheral on a common chip | `./generate.sh --output /tmp/halgen-test` |
| Shared register or bitfield generation | focused tests, then `./generate.sh --output /tmp/halgen-test` |
| Supplemental docs behavior | focused tests, then `./generate.sh --output /tmp/halgen-test` |
| New peripheral generator | focused tests, then `./generate.sh --all --output /tmp/halgen-test` |
| CLI output path handling | `./generate.sh --output /tmp/halgen-test` |
| Broad architecture change | full tests, then `./generate.sh --all --output /tmp/halgen-test` |

Use `ATmega328P` as the representative chip unless the change targets another device.

## Generated Output Policy

Do not fix generated code by editing `Output/`. Fix the source that produced it: generator code, supplemental JSON, boilerplate templates, or ATDF input.

## Data pipeline: vendor, patch, supplemental (ARM)

Each ARM chip is generated from three layers, applied in this order:

1. **Vendor file.** `svds/<Device>.svd`, exactly as published and pinned in `svds/MANIFEST.md`. It is never edited.
2. **Patches.** `patches/<Device>.json`, optional declarative corrections to vendor facts. If the file is missing, no patches are applied. If any patch does not apply, generation fails.
3. **Supplemental data and names.**
   - **Curated tier** (default, `halgen arm`): `docs/arm/<Device>.json` and `docs/arm/general.json`, as before.
   - **Generated-only tier** (`halgen arm --generated-only`): the per-chip JSON is ignored. Names that `docs/arm/general.json` does not supply come from the shared naming dictionary `docs/naming.json`. Anything still unmapped keeps its datasheet name. Members declared more than once in the same type are then renamed automatically.

Every run writes `<output>/<Device>.generation-report.json`. It records the tier, the vendor file, the patch file and the patches applied, and each register and bitfield name with its source: `supplemental`, `general`, `dictionary` or `raw`. It also lists the collisions that were resolved. The golden checks confirm the report is valid JSON but do not compare it.

### Patch format

```json
{
  "format": "halgen-svd-patch",
  "version": 1,
  "device": "ATSAMD21E18A",
  "patches": [
    { "path": "SERCOM1.SPI.CTRLB", "set": { "description": "..." }, "reason": "why" },
    { "path": "PM.RCAUSE", "set": { "size": "8" }, "setAttributes": { "derivedFrom": "..." } },
    { "path": "PM.RCAUSE", "addField": { "name": "X", "description": "...", "bitOffset": 7, "bitWidth": 1 } },
    { "path": "PM.OLDREG", "delete": true }
  ]
}
```

- A path is made of SVD `<name>` values: `PERIPHERAL`, `PERIPHERAL.REGISTER`, `PERIPHERAL.REGISTER.FIELD`, or `PERIPHERAL.CLUSTER.REGISTER[.FIELD]`.
- A peripheral declared with `derivedFrom` is patched through the peripheral it derives from. A patch on `SERCOM1.SPI.CTRLB` therefore changes `SERCOM0`'s register, which SERCOM1–3 share.
- `set` can change these child elements:
  - peripheral: `description`, `baseAddress`
  - cluster: `description`, `addressOffset`
  - register: `description`, `addressOffset`, `size`, `access`, `resetValue`, `resetMask`, `modifiedWriteValues`, `readAction`
  - field: `description`, `bitOffset`, `bitWidth`, `access`, `modifiedWriteValues`, `readAction`
- Generation fails if a path does not resolve, if a `set` key is not allowed, if an added field already exists, if the device does not match, or if the format or version is unknown.
- `patches/ATSAMD21E18A.json` currently contains no patches.

### Naming dictionary

`docs/naming.json` has `registers` and `bitfields` lists. Each entry has `names` (datasheet tokens) and a `variableName`, plus an optional `peripheral` and, for bitfields, an optional `register`. The most specific match wins: peripheral and register, then register, then the bare token.

The dictionary is seeded from `docs/arm/ATSAMD21E18A.json`, `docs/arm/general.json`, a few FortyEight SERCOM names, and `docs/general.json`. It is only used by the generated-only tier, so curated output stays byte-identical.

### Collision rule

This applies to the generated-only tier. If a name is declared more than once in the same type or extension, every declaration of that name becomes `<register><Name>`. `<register>` is the lowerCamel name of the register section the declaration is in. If the new name is still taken, a numeric suffix is added. With the current dictionary, ATSAMD21E18A only needs this for DMAC `FERR`, which becomes `intpendFrameError` and `chstatusFrameError`.

### Goldens

- `Tests/Golden/ARM`: curated tier, checked by `Scripts/golden-arm.sh`.
- `Tests/Golden/ARM-generated`: generated-only tier, checked by `Scripts/golden-arm.sh --generated-only`.
- `Scripts/check-arm-compile.sh` and `Scripts/check-arm-compile.sh --generated-only` compile each tier for armv6m.

The AVR "skip if no docs" rule is unchanged.
