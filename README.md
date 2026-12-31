# HALGEN - Swift HAL Generator

HALGEN generates Swift hardware abstraction layers for AVR microcontrollers.
It reads bundled ATDF (Atmel Device File) XML descriptions, merges them with
supplemental JSON documentation, and emits formatted Swift source for each chip.

It also generates ARM (SAMD21) output from CMSIS-SVD files through the
`halgen arm` subcommand. The ARM generator was imported from Friso De Backer's
[HALGEN-ARM](https://github.com/frisodebacker/HALGEN-ARM) fork; see
[Credits](#credits).

```text
atdf/*.atdf + docs/general.json + docs/<Chip>.json
    -> GenerationPipeline
    -> Output/<Chip>/...
```

HALGEN is a command-line generator built as a Swift package. See
[docs/ROADMAP.md](docs/ROADMAP.md) for the plan to unify AVR and ARM generation.

Bundled ATDF files originate from: http://packs.download.atmel.com

## Contributing

Start with `CONTRIBUTING.md` if you are changing generator behavior, adding a
peripheral, updating supplemental documentation, or preparing a contribution for
review.

The deeper contributor guides live under `DeveloperDocs/`:

- `DeveloperDocs/ARCHITECTURE.md` explains the generator pipeline and codebase layout.
- `DeveloperDocs/DOCUMENTATION_SYSTEM.md` explains `docs/general.json`, chip JSON files, templates, and missing-data logs.
- `DeveloperDocs/ADDING_PERIPHERALS.md` explains how to add or change peripheral generators.
- `DeveloperDocs/TESTING_AND_GENERATION.md` collects build, generation, and test commands.

## Requirements

- macOS with Swift 5.9 or later (full Xcode provides XCTest for running tests)
- Xcode command line tools pointed at the full Xcode app:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```

## Quick Start

Use the helper script at the project root. It builds the CLI in Release and
then runs it.

```bash
./generate.sh
./generate.sh --all
./generate.sh --output /tmp/halgen-test
./generate.sh --all --output /tmp/halgen-test
```

Default behavior:

| Invocation | Result |
| --- | --- |
| `./generate.sh` | Generate `ATmega328P` into `Output/` |
| `./generate.sh --all` | Generate every bundled `.atdf` file in `atdf/` |
| `./generate.sh --output <path>` | Write output to a custom directory |

Show CLI help:

```bash
./generate.sh --help
```

## Build And Run The CLI Directly

If you want to build and invoke the binary yourself:

```bash
swift build -c release --product halgen

.build/release/halgen [--all] [--output <path>]

```

Or build and run in one step:

```bash
swift run halgen
swift run halgen --all --output /tmp/halgen-test
swift run halgen --help
```

## ARM Generation (CMSIS-SVD)

ARM generation is a subcommand, so existing AVR invocations and defaults are
unchanged:

```bash
swift build -c release --product halgen

.build/release/halgen arm                                  # every SVD in svds/ -> Output/
.build/release/halgen arm --input svds/ATSAMD21E18A.svd --output /tmp/halgen-arm
.build/release/halgen arm --help
.build/release/halgen arm --generated-only --output /tmp/halgen-arm-generated   # no per-chip docs JSON
```

Currently `svds/` contains `ATSAMD21E18A.svd`, and the generator emits PORT/GPIO,
GCLK, PM, SERCOM0–3 and DMAC into `Output/ATSAMD21E18A/Sources/SAMD21/`. ARM
supplemental documentation lives in `docs/arm/` (`general.json`,
`ATSAMD21E18A.json`, templates). The SVD is pinned unchanged; its origin is
recorded in `svds/MANIFEST.md`.

## Generated Output

HALGEN currently generates these peripheral families:

- CPUCore
- GPIO
- ADC
- Timers
- UART
- SPI
- TWI

Representative output for `ATmega328P`:

```text
Output/
|-- ATmega328P/
|   `-- module/
|       |-- AnalogToDigitalConverter.swift
|       |-- CPUCore.swift
|       |-- GPIO.swift
|       |-- SPI/
|       |   |-- SPI.swift
|       |   `-- SPI0.swift
|       |-- Timer/
|       |   |-- Timer0.swift
|       |   |-- Timer1.swift
|       |   `-- Timer2.swift
|       |-- TwoWireInterface/
|       |   |-- TwoWireInterface.swift
|       |   `-- TwoWireInterface0.swift
|       `-- UART/
|           |-- UART.swift
|           `-- UART0.swift
|-- formatting-report.txt
`-- logs.json
```

`logs.json` records missing supplemental documentation for each chip. It also
includes top-level exported/skipped chip counts, and any missing items are
grouped by peripheral so follow-up audit tooling can work directly from the log.

`formatting-report.txt` captures diagnostics from the code formatter that runs on
every generated file.

## CoreAVR Parity Tracker

CoreAVR is the handwritten HAL project used as the reference implementation for
HALGEN output. This table tracks what is still missing or incomplete compared to
[CoreAVR](https://github.com/pdshelley/CoreAVR).

| CoreAVR area | HALGEN status |
| --- | --- |
| GPIO | Generated |
| ADC | Generated |
| Timers | Generated |
| UART | Generated |
| SPI | Generated |
| TWI / TwoWireInterface | Generated |
| CPUCore | Partial |
| EEPROM | Missing |
| Interrupts / EXINT | Missing |
| InterruptHandler | Missing |
| Power management / sleep | Partial |
| `atomic` critical sections | Partial |
| Generated package README | Partial |
| S4A/package support files | Partial |

## Supplemental Documentation

The files in `docs/` add naming, access metadata, and richer documentation on
top of the raw ATDF input:

- `docs/general.json` contains shared aliases and reusable metadata.
- `docs/<Chip>.json` contains chip-specific register and bitfield details.
- `docs/SUPPLEMENTAL_DOCUMENTATION.md` documents the expected shape, precedence,
  and fallback behavior for these JSON files.
- Missing entries fall back to generated names and are reported in `logs.json`.

This is the preferred way to improve generated output. Avoid hand-editing files
under `Output/` unless you are only inspecting generated results.

Use `docs/SUPPLEMENTAL_DOCUMENTATION.md` for stable contributor guidance.
`docs/README.md` is reserved for generated audit output.

### Audit Missing `general.json` Entries

Use `Scripts/audit_general_json.py` to regenerate the grouped audit report in
`docs/README.md`.

Preferred workflow after a full generation pass:

```bash
./generate.sh --all
python3 Scripts/audit_general_json.py --logs Output/logs.json
```

What it does:

- Uses `logs.json` as the source of aliases the generator actually reported as missing
- Reads the per-peripheral grouping directly from `logs.json`
- Cleans suggested `variableName` values and groups aliases within the same peripheral family
- Writes the report to `docs/README.md`

If you do not have a fresh `logs.json`, it can still fall back to a direct scan:

```bash
python3 Scripts/audit_general_json.py
```

No script edits or extra flags are needed for new peripherals when you use the
logs-based workflow. The script reads whatever peripheral names are present in
`logs.json`. If you use the direct-scan fallback, it groups entries by ATDF
module name automatically.

### Prune Stale `general.json` Aliases

Use `Scripts/prune_general_json_aliases.py` to remove aliases from
`docs/general.json` that no longer exist in any bundled `atdf/*.atdf` file.

```bash
python3 Scripts/prune_general_json_aliases.py --dry-run
python3 Scripts/prune_general_json_aliases.py
```

What it does:

- Scans every register and bitfield name in `atdf/*.atdf`
- Compares those names against the aliases in `docs/general.json`
- Removes only the missing alias when an entry still has other valid aliases
- Removes the whole JSON object when its only alias is stale
- Prints each removal exactly as it happens, for example:

```text
Removed alias: section=registers variableName=outputCompareRegister alias=OCR1
```

Use `--dry-run` to preview removals without writing back to `docs/general.json`.

## Repository Layout

```text
HALGEN/
|-- generate.sh
|-- atdf/
|-- svds/
|-- docs/
|   `-- arm/
|-- Output/
|-- Scripts/
|-- Package.swift
|-- Package.resolved
|-- SwiftARMGenerator/
|-- SwiftAVRGenerator/
|   |-- CLI/
|   |-- Generators/
|   |-- CodeGeneration/
|   |-- Documentation/
|   `-- AVRToolsDeviceFile/
|-- SwiftAVRGeneratorTests/
`-- Tests/Golden/
    |-- AVR/
    `-- ARM/
```

- `SwiftARMGenerator/` contains the imported ARM SVD front end and ARM generators.

- `SwiftAVRGenerator/CLI/` contains the command-line entry point.
- `SwiftAVRGenerator/Generators/` contains the generation pipeline and
  peripheral generators.
- `SwiftAVRGenerator/Documentation/` contains the supplemental doc models and
  loader.
- `Scripts/audit_general_json.py` rebuilds the missing `general.json` audit
  report.
- `Scripts/prune_general_json_aliases.py` removes stale `general.json` aliases
  that no longer appear in the bundled ATDF files.
## Development

Build the library and CLI in debug mode:

```bash
swift build
```

Run the unit tests:

```bash
swift test
```

Check generated AVR and ARM output against the committed baselines:

```bash
Scripts/golden.sh
Scripts/golden-arm.sh
```

Compile the generated ARM output for `armv6m-none-none-eabi` (needs a Swift
toolchain with Embedded Swift support, e.g. Swift 6.4.4 from swift.org):

```bash
SWIFTC=~/Library/Developer/Toolchains/swift-6.4.4-RELEASE.xctoolchain/usr/bin/swiftc Scripts/check-arm-compile.sh
```

Run both the unit tests and the golden check, as CI does:

```bash
Scripts/test.sh
```

Only update the baseline when a change to generated output is intentional, using
`Scripts/golden.sh --update`.

## Credits

- **Friso De Backer** wrote the ARM/CMSIS-SVD generator in
  [frisodebacker/HALGEN-ARM](https://github.com/frisodebacker/HALGEN-ARM)
  (February–June 2026), imported here as `SwiftARMGenerator/`. Friso also
  contributed AVR work, including the interrupt generation on
  `feature/add-interrupts`. See [NOTICE](NOTICE).
