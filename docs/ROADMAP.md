Unify HALGEN into one generator with a shared pipeline and separate AVR/ARM front-ends. Keep the current AVR emitter frozen until golden files exist. Do not merge `frisodebacker/HALGEN-ARM` as-is: that fork deleted the AVR tree.

This is a plan only. No code was changed, no branch was pushed, and no pull request was opened.

## Current state

| Repo | Branch inspected | Role |
| --- | --- | --- |
| `pdshelley/HALGEN` | `develop` (`69b2ff9`) | AVR generator, CLI + SwiftUI app, 213 ATDF files |
| `pdshelley/HALGEN` | `feature/add-interrupts` (`4647bd8`) | Unmerged EXINT + `InterruptVector` work by Friso |
| `frisodebacker/HALGEN-ARM` | `develop` (`dd31a07`), `feature/refactoring` (`a856b14`) | SVD generator for ATSAMD21E18A only |
| `pdshelley/CoreAVR` | `develop` | Hand-written ATmega328P HAL and style target |
| `pdshelley/FortyEight` | `feature/SERCOM` | Hand-written SAMD21 HAL used by the product |
| `pdshelley/SAMD21E` | `neopixel-dmac-swift`, `feature/I2C` | Generated ARM samples plus hardware notes |

HALGEN today is Xcode-only. `generate.sh` runs `xcodebuild` for `SwiftAVRGeneratorCLI`. There is no `Package.swift`, no `.github/workflows`, and tests live in `SwiftAVRGeneratorTests` as XCTest against the app module. The README parity table is slightly stale: EEPROM is generated on `develop` (`EEPROMGenerator` in `GeneratorRegistry.swift`), while interrupts remain missing on `develop`.

`feature/add-interrupts` adds `SwiftAVRGenerator/Generators/Peripherals/Interrupts.swift`, docs, and tests, but it branched before CPUCore/EEPROM landed. It still needs a rebase onto current `develop`. CoreAVR already has `Sources/CoreAVR/module/Interrupts.swift` and `InterruptHandler.swift`.

HALGEN-ARM diverged hard: GitHub compare of `pdshelley/HALGEN` `develop` vs `frisodebacker/HALGEN-ARM` `develop` is **27 commits ahead, 30 behind**. The fork removed `SwiftAVRGenerator/`, `atdf/`, tests, and the app, then added `SwiftARMGenerator/` and `SVDs/ATSAMD21E18A.svd`. `feature/refactoring` is one extra commit on top of that ARM tree.

FortyEight could not be `git clone`d from this environment (private repo, HALGEN-scoped credentials). It was read through the GitHub API on `feature/SERCOM`.

---

## 1. Unify or keep separate?

**Recommendation: one tool, shared IR and pipeline, pluggable front-ends and back-ends.**

The two codebases already share the same design, then split:

| Layer | HALGEN `develop` | HALGEN-ARM `develop` |
| --- | --- | --- |
| Input | ATDF XML via XMLCoder → `AVRToolsDeviceFile` | CMSIS-SVD via custom `SVDDecoder` → `SVDDevice` |
| Docs | `docs/general.json` + `docs/<Chip>.json`, alias lookup | Same idea, plus scoped keys such as `GCLK.CTRL.SWRST` |
| Pipeline | `GenerationPipeline` + `PeripheralGenerator` + `GeneratorRegistry` | Same protocol names, typed to `SVDDevice` |
| Emitters | AVR 8/16-bit `_volatileRegisterReadUInt8`, split 16-bit L/H | ARM 8/16/32-bit, SERCOM modes, GCLK packing |
| Package | `docs/coreavr-package/` → `CoreAVR` | `docs/corearm-package/` → `CoreARM` |
| UI | CLI is primary; SwiftUI app still exists | CLI only |
| Tests | XCTest, no golden files | None |

Fully separate tools would keep duplicating docs, formatting, naming, packaging, and CI. That is already how the ARM work stalled.

Separate tools sharing a core library is a reasonable halfway house, but it still leaves two Xcode projects, two CLIs, and two release trains.

A single tool matches how both trees already work: decode → supplemental docs → peripheral generators → format → export a Swift package.

### Can ATDF alone cover SAMD21?

Microchip’s `SAMD21_DFP` 3.9.287 includes both `samd21a/atdf/ATSAMD21E18A.atdf` and `samd21a/svd/ATSAMD21E18A.svd`. The ATDF is a real register map: architecture `CORTEX-M0PLUS`, modules including GCLK, PORT, SERCOM, DMAC, USB, NVMCTRL, NVIC, SysTick, with sizes in bytes (`1`/`2`/`4`) and absolute instance offsets such as SERCOM0 at `0x42000800`.

ATDF alone is **not** enough for the current generator, and it should not be the only ARM input:

- Current `AVRToolsDeviceFile` is AVR-shaped. SAM ATDF uses schema `4.3.1` vs AVR `0.3`, adds `events` and `parameters`, uses `exec="true"` instead of `exec="1"`, and PORT instances contain **two** `register-group`s (`PORT` and `PORT_IOBUS`). `AVRDevices.Instance.registerGroup` is a single optional group.
- SERCOM ATDF repeats `CTRLA` once per mode (`I2CM`, `SPIM`, …). SVD models that as clusters.
- Current AVR `RegisterGenerator` splits size-2 registers into `L`/`H` bytes. That is correct for AVR `UBRR0` and wrong for SAM `GCLK.CLKCTRL`.
- SVD is stronger for ARM: bit widths, enumerated values, `derivedFrom`, clusters, and `modifiedWriteValues`. The pack SVD is ~1.0 MB vs ~383 KB ATDF.

Use **ATDF for AVR**, **SVD for SAM/ARM**, and treat SAM ATDF as a later cross-check or pinmux source. Do not stretch the AVR ATDF decoder to emit SAM HALs.

### Trade-offs of unifying

**Gains:** one docs pipeline, one formatter, one package exporter, one CI, shared naming (`softwareReset` rather than `swrst`), and a path to prebuilt per-chip packages.

**Costs:** ARM work must not disturb AVR output; SVD and ATDF stay different front-ends; SAMD21 needs a different MMIO policy than ATmega328P.

**Risk if delayed:** FortyEight keeps a hand-written HAL, SAMD21E keeps copied generated files, and the ARM fork keeps drifting.

---

## 2. Target architecture and migration

Keep HALGEN as the product name. Internally, split packages rather than folders inside one Xcode target.

```text
HALGEN/
  Package.swift                 # CLI + libraries; Xcode app can stay a thin wrapper
  Sources/HALGENCore/           # IR, docs loader, formatter, package export
  Sources/HALGENATDF/           # AVR ATDF front-end
  Sources/HALGENSVD/            # ARM SVD front-end (from Friso)
  Sources/HALGENAVR/            # existing AVR peripheral generators
  Sources/HALGENARM/            # SAMD21 generators
  Sources/halgen/               # CLI
  App/                          # optional SwiftUI, not required for CI
  atdf/  svds/  docs/avr/  docs/arm/
  Tests/Golden/AVR/  Tests/Golden/ARM/
```

Shared IR should be architecture-neutral: device, peripheral instance, register, field, access width, address, interrupt. Front-ends fill it. Back-ends emit AVR or ARM Swift. Peripheral generators stay family-specific: AVR UART is not SAM SERCOM.

### Migration path that protects AVR

1. **Golden-master current `develop` first.** Generate all 213 chips, store hashes or selected full files (`ATmega328P`, `ATmega2560`, `ATtiny85`, `ATmega4809`). CI fails on any AVR diff.
2. Add `Package.swift` without changing emitters. Keep `xcodebuild` working until the CLI builds with SwiftPM.
3. Extract `HALGENCore` with no output change.
4. Land `feature/add-interrupts` after rebase, with its own golden update.
5. Import ARM beside AVR. Do not rewrite AVR generators to the ARM register helper.
6. Only after goldens are green, consider a shared register emitter with an explicit AVR vs ARM policy.

Byte-for-byte AVR output is the right gate for the import. After that, intentional AVR changes should update goldens in the same PR.

### Bringing Friso’s fork in

Do **not** merge `HALGEN-ARM` `develop` into HALGEN `develop`. That merge would delete AVR.

Preferred history path:

1. Add `https://github.com/frisodebacker/HALGEN-ARM` as a remote.
2. Create `import/halgen-arm` from HALGEN `develop`.
3. Copy ARM sources into `Sources/HALGENSVD` and `Sources/HALGENARM`, preserving Friso’s copyright headers (`Created by Friso De Backer`).
4. Record the import in the commit message and `NOTICE`/`README`: original work from `frisodebacker/HALGEN-ARM` `develop` and `feature/refactoring`, authored by Friso De Backer, April–June 2026.
5. Keep the fork public and unarchived as the historical source.

If a true merge commit is wanted later, merge with `--allow-unrelated-histories` only after the AVR tree is restored in the merge result. Attribution matters more than making GitHub show a single merge button.

Take from `develop`: SVD parser, scoped docs, GPIO/SERCOM/GCLK/PM/DMAC generators, `docs/ATSAMD21E18A.json`.

Take from `feature/refactoring` only after review: native 8/16-bit pointer access. That branch’s `RegisterGenerator.swift` uses `UnsafeMutablePointer<UInt8/UInt16>`, while `develop` still does aligned 32-bit read-modify-write. SAMD21E `DMAC_DEBUG_LOG.md` shows why that choice matters.

### Naming

Match CoreAVR and FortyEight, not CMSIS token names:

- Registers: `controlA`, `dataDirection`, `clockControlRegister`
- Bits: `softwareReset`, `enable` — FortyEight `SERCOM0-SPI.swift` already uses `softwareReset`; generated SAMD21E `SERCOM3.swift` still emits `swrst`
- Keep datasheet tokens in comments (`AKA: SWRST`)
- GPIO: `GPIO.PORTA`, `DigitalPin`, `AtomicPort` with `DIRSET`/`OUTCLR`
- Packages: `CoreAVR` for AVR, and a SAM module name to be chosen (`SAMD21` matches FortyEight better than `CoreARM`)

ARM docs already use scoped keys. Port that to AVR as well; HALGEN issue #20 is the same CTRLA-without-context bug.

---

## 3. Output and distribution

Consumers should add a chip package and never run HALGEN.

**Recommended shape:** one public monorepo `pdshelley/HALPackages` generated by CI, plus optional split repos later.

SwiftPM needs `Package.swift` at the repo root, so a monorepo should expose one product per chip:

```swift
.library(name: "ATmega328P", targets: ["ATmega328P"])
.library(name: "ATSAMD21E18A", targets: ["ATSAMD21E18A"])
```

Repo-per-chip is nicer for clone size, but 213 AVR chips plus SAM variants is a lot of GitHub surface. Start with the monorepo. Split a chip repo only when a consumer needs it.

**Versioning**

- HALGEN itself: semver tags on the generator.
- Packages: `halgen-<generatorVersion>+<devicePackVersion>`, for example `0.4.0+samd21-3.9.287`.
- Breaking rename (`swrst` → `softwareReset`) is a major bump for that chip package.

**CI regeneration**

On HALGEN `develop` / release tags: build CLI → generate selected chips → golden diff → compile-test → open a packages PR. Full 213-chip publish can wait until goldens exist.

**Docs**

Each chip package gets a generated README listing modules, source pack version, and “generated by HALGEN, do not hand-edit.”

**CoreAVR’s place**

Keep `pdshelley/CoreAVR` as the handwritten ATmega328P reference, S4A package, and API spec. Generated `ATmega328P` should match that API. Other AVR chips are generated-only. CoreAVR `feature/HALGEN-output` is an older snapshot and should not become the distribution channel.

FortyEight should eventually depend on `ATSAMD21E18A` instead of vendoring `Sources/SAMD21`. Until USB/NVM/SYSCTRL exist, keep FortyEight’s hand-written files as the oracle.

---

## 4. Quality

### Testing strategy

| Layer | What | Where |
| --- | --- | --- |
| Unit | Docs merge, naming, access width, formatter | `swift test` / XCTest |
| Golden | Generated Swift for representative chips | CI diff |
| Host compile | Generated package builds | macOS `swift build` |
| Cross compile | AVR `avr-none-elf` or S4A; ARM `armv6m-none-none-eabi` | Mac mini with Embedded Swift snapshot |
| Hardware later | Blink, SERCOM, DMAC NeoPixel, USB CDC | QT Py SAMD21, existing SAMD21E flow |

HALGEN tests today do not compile generated HALs. `testExportAllWritesCoreAVRPackageShape` only checks package layout.

### Known pitfalls

From `SAMD21E` `neopixel-dmac-swift` `DMAC_DEBUG_LOG.md` and the two ARM register emitters:

- 32-bit access to 8/16-bit registers hard-faults or clobbers neighbors. GCLK `CTRL`/`STATUS`/`CLKCTRL` share one word; DMAC `CHID` is 8-bit at `0x3F`.
- HALGEN-ARM `develop` uses 32-bit RMW for 8/16-bit registers. `feature/refactoring` uses native-width pointers. SAMD21E working DMAC code uses native `UInt8`/`UInt16` stores.
- 32-bit RMW on GCLK can write the read-only `STATUS` byte.
- `_volatileRegisterWriteUInt32` hard-faulted on some DMAC/SRAM writes under Embedded Swift WMO/`-Osize`; direct `UnsafeMutablePointer.pointee` stores worked. Treat the MMIO primitive as part of the ABI and golden-test it.
- Write-one-to-clear and `INTFLAG` must not use read-modify-write.
- USB and SERCOM reuse offsets by mode; generators must emit mode namespaces, as FortyEight and HALGEN-ARM already do.
- AVR 16-bit registers need `atomic {}`. The unused no-op `atomic` in the ARM `Utilities.swift` template was removed; ARM registers are at most 32 bits, so no critical section is needed.

### Gaps for FortyEight / SAMD21

HALGEN-ARM generates PORT/GPIO, SERCOM0–3, GCLK, PM, DMAC. FortyEight `feature/SERCOM` also has hand-written `SystemController.swift`, `NonvolatileMemoryController.swift`, and `USB.swift`. SVD/ATDF also expose ADC, DAC, AC, EVSYS, EIC, RTC, TC3–5, TCC0–2, WDT, SYSCTRL, NVMCTRL, USB, NVIC, SysTick.

Priority for FortyEight:

1. Correct 8/16/32-bit access policy
2. GPIO + SERCOM + GCLK + PM at FortyEight naming
3. SYSCTRL clocks
4. NVIC/SysTick/EIC interrupts
5. NVMCTRL
6. USB register map (TinyUSB still owns the runtime)
7. EVSYS, timers, ADC

AVR must not regress: keep GPIO, ADC, timers, UART, SPI, TWI, CPUCore, EEPROM; finish interrupts from `feature/add-interrupts`.

---

## 5. Phased plan

Effort is relative size, not calendar time.

| Phase | Work | Size | Automatable |
| --- | --- | --- | --- |
| 0 | Headless CLI: `Package.swift`, `scripts/build.sh`, `scripts/test.sh`, `scripts/generate.sh` | M | Yes, after scripts exist |
| 1 | AVR golden files for current `develop` | M | Generation/diff yes; first baseline review is human |
| 2 | Rebase and land `feature/add-interrupts` | S–M | Tests yes; API match to CoreAVR is human |
| 3 | Import ARM front-end beside AVR, no AVR output change | L | Copy/CI yes; access-width policy is human |
| 4 | SAMD21 register policy + rename to FortyEight style | M | Goldens yes; datasheet checks human |
| 5 | First `ATSAMD21E18A` package FortyEight can compile against | L | Compile yes; hardware bring-up human |
| 6 | SYSCTRL, NVIC/SysTick, NVM, USB map, EVSYS | L | Generation yes; behavior human |
| 7 | HALPackages publish + FortyEight dependency switch | M | CI yes; version policy human |
| 8 | More SAMD21 family chips, then other SAM | L | Mostly CI after SAMD21E18A is solid |

Do phase 0–1 before any unification edits. That is the anti-zeal guardrail.

### Software factory / Mac mini CI

Paul’s RepoKit (`pdshelley/RepoKit`) onboards private repos with `main`, `Package.swift`, and `scripts/repo-test.sh`. HALGEN today is public, default branch `develop`, Xcode-only, and has no `Package.swift`. RepoKit will not detect it as a Swift package.

**What headless HALGEN needs**

On the Mac mini / Pondermatic:

- Full **Xcode**, not only Command Line Tools. Current docs require `xcodebuild`. RepoKit’s own notes say Pondermatic CLT lacks XCTest.
- `xcode-select` pointing at Xcode.
- Network for SwiftPM (`XMLCoder` 0.18.0, `swift-syntax` 602.0.0).
- For app/UI tests: a logged-in GUI session. CLI CI should skip UI tests.

On Linux, including this planning VM: **not possible today**. There is no `swift` or `xcodebuild` here, and the project has no `Package.swift`. After a Package.swift exists, the **generator** can `swift build`/`swift test` on Linux. The SwiftUI app cannot. Generated AVR/ARM HALs still need cross toolchains to compile.

Minimum scripts for the factory:

```bash
scripts/build.sh      # swift build -c release   # after Package.swift; else xcodebuild CLI
scripts/test.sh       # swift test or xcodebuild test with CODE_SIGNING_ALLOWED=NO
scripts/generate.sh   # wrap current generate.sh, write to a temp dir
scripts/golden.sh     # generate + diff Tests/Golden
```

Until Package.swift exists, Mac CI can still run:

```bash
xcodebuild -project SwiftAVRGenerator.xcodeproj -scheme SwiftAVRGeneratorCLI \
  -configuration Release -destination "platform=macOS,arch=arm64" \
  -derivedDataPath .build CODE_SIGNING_ALLOWED=NO
xcodebuild test -project SwiftAVRGenerator.xcodeproj -scheme SwiftAVRGenerator \
  -destination "platform=macOS,arch=arm64" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGN_IDENTITY="" DEVELOPMENT_TEAM=""
```

RepoKit onboarding should wait until HALGEN has those scripts. Use `--type script` if the repo stays Xcode-first.

---

## Open questions for Paul

1. Should the first unified milestone be “AVR goldens + Package.swift”, with ARM import only after that?
2. Keep the SwiftUI app, or make CLI the only supported interface?
3. SAM package/module name: `ATSAMD21E18A`, `SAMD21`, or `CoreARM`?
4. Is native-width MMIO the SAMD21 rule, with 32-bit access only for 32-bit registers?
5. Should FortyEight switch to a generated package as soon as GPIO/SERCOM/GCLK/PM match, or only after USB/NVM/interrupts?
6. Monorepo `HALPackages` first, or repo-per-chip from day one?
7. Should CoreAVR remain handwritten for ATmega328P indefinitely?
8. Can the Mac mini CI runner use full Xcode, or only Command Line Tools?
9. Should HALGEN stay public, given RepoKit currently expects private repos?
10. Credit line for Friso: README only, or also `NOTICE` and generated file headers?

The next useful action is phase 0–1: make HALGEN buildable from scripts, freeze AVR goldens, then import ARM beside that frozen baseline.
---

## Decisions (Paul, 2026-12-30)

- One unified, CLI-only HALGEN (SwiftUI app dropped), with LLVM-style pluggable front ends (ATDF for AVR, SVD for ARM) and back ends.
- Import Friso De Backer's HALGEN-ARM work beside AVR rather than merging the fork. Credit Friso in file author headers and wherever else it's conventional.
- FortyEight keeps its hand-written SAMD21 HAL until the generated package reaches feature parity.
- Generated chips are published from a `HALPackages` monorepo, possibly under the S4A org later.
- HALGEN keeps its current public visibility, and promotion waits until it has been cleaned up.
- CI: PR checks run on GitHub's free hosted runners (macos-latest), and Pondermatic builds main after merge. No paid GitHub features.
- Order: AVR golden baseline first (PR #33), then fix the pre-existing failing unit tests, then phase 0 (Package.swift, CLI-only), which must pass the goldens unchanged.

## Data model: vendor files, patches, supplemental files (decided 2026-12-30)

**Principle: supplemental data improves output and never gates it.** Today 206 of the 213 ATDF chips are skipped for missing docs. Under this model every chip generates.

Each chip is built from three layers, applied in this order:

1. **Vendor file (untouched, version-pinned).** The ATDF or SVD exactly as Microchip ships it, recorded with its pack name and version (e.g. `SAMD21_DFP 3.9.287`). Never edit it by hand.
2. **Patches: corrections to vendor facts (optional).** Small declarative files (YAML or JSON) that fix things the vendor got wrong or left out: bit widths, missing registers or fields, wrong access types, misnamed fields, bad enum values. This follows the Rust embedded ecosystem's approach (e.g. stm32-rs with `svdtools`), which applies small YAML patches to pristine vendor files instead of forking them. When a new pack ships, re-apply the patches and review whatever fails to apply.
3. **Supplemental files: API intent (optional).** Information that was never in the vendor file: readable names, groupings, docs and examples, convenience APIs, and how the HAL should feel. Paul owns this layer. It extends today's `docs/general.json` and per-chip JSON with scoped keys (e.g. `GCLK.CTRL.SWRST`).

**Best-effort generation without layers 2 and 3:**
- A shared naming dictionary maps common datasheet tokens to readable names across all chips and families (e.g. `SWRST` → `softwareReset`, `CTRLA` → `controlA`, `DOPO` → `dataOutPinout`, `DIRSET` → `dataDirectionSet`). It grows from `general.json`.
- Anything the dictionary can't map keeps its datasheet name, so the output is correct, just less readable. The datasheet token always stays in doc comments (`AKA: SWRST`).
- Access width always comes from the vendor or patch data (native-width MMIO), never from a default.

**Transparency:**
- Every run writes a report per chip listing what was patched, what came from supplemental files, and what was defaulted or left raw.
- Every published package is labeled with its tier: **generated** (vendor file plus dictionary only) or **curated** (patched and/or supplemented and reviewed). Priority chips (ATmega328P, ATSAMD21E18A) get curated first.

**Testing:**
- Goldens cover both tiers: a curated chip (ATmega328P) and at least one generated-only chip, so the default naming path is also guarded.
- If a patch fails to apply, or targets an element that doesn't exist, the build fails rather than silently skipping it.

**Roadmap impact:** drop the "skip if no docs" rule as part of the front-end/IR refactor (after phase 0). Expanding from 7 exported AVR chips to all 213 then becomes an intentional golden update in its own PR.
