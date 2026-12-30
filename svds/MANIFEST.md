# SVD manifest

Vendor files in this directory are kept exactly as published. Do not edit them
by hand; corrections belong in separate patch files (see docs/ROADMAP.md).

| File | Device | SVD `<version>` | SHA-256 |
| --- | --- | --- | --- |
| `ATSAMD21E18A.svd` | ATSAMD21E18A (Cortex-M0+) | D | `cba88a80d5aebb8427255f9ff5dbc331527596395deccbfb6e141a83c0cee5a9` |

## Origin

- Imported unchanged from Friso De Backer's fork
  [frisodebacker/HALGEN-ARM](https://github.com/frisodebacker/HALGEN-ARM),
  branch `feature/refactoring` at `a856b14`, path `SVDs/ATSAMD21E18A.svd`
  (added there in commit `2eba47b`, "Added correct svd file ...", 2026-04-24).
- Upstream publisher: Microchip Technology Inc., SAMD21 Device Family Pack
  (`Microchip.SAMD21_DFP`), file `samd21a/svd/ATSAMD21E18A.svd`, Apache-2.0
  (see the license text inside the file).

## Pack version

The exact DFP release is **not recorded** in the fork and cannot be determined
from the file alone. The file is byte-for-byte identical (same SHA-256) to
`samd21a/svd/ATSAMD21E18A.svd` in every `Microchip.SAMD21_DFP` release from
**2.0.4 through 3.6.144** (2.0.4, 3.0.23, 3.1.71, 3.2.90, 3.3.98, 3.4.116,
3.5.132, 3.6.144), checked against https://packs.download.microchip.com/.
Releases 3.7.262, 3.8.270 and 3.9.287 ship different files (SVD `<version>` 0).

Treat the pinned input as "SAMD21_DFP 2.0.4–3.6.144, SVD revision D". If a
specific pack release is chosen later, record it here.
