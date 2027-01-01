# working-rules.md — the standing rules for this repository

Covers: what an example folder must hold, where code comes from, file headers, user-owned files, network
examples, scripts and disk use. Last verified 2026-12-09. The workspace floor applies on top of these:
`../../workspace/cmem/working-rules.md` and `../../workspace/cmem/tooling-rules.md` (git, privacy, scripts, scratch).

## What a finished example folder holds

- One file per language, named `main_<key>.<ext>`, for the keys in `scripts/lib/paths.ts` (`LANG_FILES`):
  c, cpp, dart, go, kt, java, py, rs, zig, swift, cs, v, ts, wasm (`main_wasm.wat`), jl, nu, vala, and (D26) c3,
  odin, d, fsx (F# script), grain (`main_grain.gr`).
  Key tinygo (D27) has no file of its own: verify builds `main_go.go` with TinyGo. Write a `main_tinygo.go` only when
  TinyGo cannot build or run `main_go.go`; it then follows the same rules as any language file.
- `expected_output.txt`: the output every language must print (compared after trimming line ends; CRLF ignored).
- `ATTRIBUTION.md` (the Rosetta Code task link and licence). Never edit it from a folder task.
- Data files the example reads (saved pages, word lists), kept once, in the folder's `rsc/` subfolder: rsxtk needs that
  name (owner, 2026-12-31). Every language opens the same `rsc/<file>`, relative to the example folder.
- Nothing else: old `TaskName_<lang>.*` files go once `scripts/cleanup.ts` finds them superseded or placeholders.
- A folder is finished only when `bun scripts/verify.ts <folder>` reports every language `pass` (or `exempt`, only
  where the owner approved it in `scripts/lib/exceptions.ts`, D20).
- The reference folder is `10_SortingAndSearching/SortingAlgorithms_BubbleSort`; match its conventions.

## Output

- Output is deterministic: fixed input, no timings, no hash-order iteration, no addresses.
- An inherently random task uses fixed input or prints only its deterministic part.
- A timing task prints its results and a fixed line on stdout and its measured times on stderr, which verify
  ignores; the folder has a normal `expected_output.txt` (D18).
- With no `main_py.py` to follow, use the data of the Rosetta Code Python or C example.
- Every program exits 0. A task about failing (an assertion) shows the passing case and prints a fixed line; the
  failing case is a comment (D13). A task asking for a test library uses plain asserts and a summary line (D14).

## Where code comes from (owner decisions D3, D4, D9; D1-D12 are in archive/design-decisions-D1-D12.md)

- R1. When Rosetta Code (RC) has a solution in the language, start from it: keep its functions, algorithm and
  structure; change only test data, printing and what the current toolchain needs.
- R2. A different output format or data on the RC page is not a reason to write a new version.
- R3. Never generate languages from a shared skeleton.
- R4. Write from another `main_` file only when RC has no usable code in that language; the header says so.
- R5. When the RC page cannot be retrieved, write from the task description; the header says so (D9).
- R6. An old `TaskName_<lang>.*` file that is an earlier copy of an RC solution counts as an RC source.
- R7. WASM is a hand-written `main_wasm.wat` (WASI preview 1), never compiled from another language.

## Headers (line 1 and line 2, in the language's comment syntax)

- Line 1: `Rosetta Code: <Task title> - <task URL>` (the URL is in the folder's ATTRIBUTION.md).
- Line 2, one of:
  - `Based on the Rosetta Code <Language> solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.`
  - `Adapted from the Rosetta Code <Language> solution (GFDL 1.3), updated for <toolchain reason>. See ATTRIBUTION.md.`
  - `Transliterated from main_<x>.<ext> (Rosetta Code has no <Language> solution). Task text: GFDL 1.3. See ATTRIBUTION.md.`
  - `Written for this collection from the task description (the Rosetta Code page could not be retrieved).
    Task text: GFDL 1.3. See ATTRIBUTION.md.`
  - From an old RC copy: `Based on the Rosetta Code <Language> solution (GFDL 1.3) saved earlier in this collection
    (<old file>), adapted to ...`
  - User-owned files: `Existing <Language> version from this collection (written before the 18-language conversion).
    Task text: GFDL 1.3. See ATTRIBUTION.md.`
- A cargo-script frontmatter (`---` ... `---`) comes first in `main_rs.rs`, the header right after it.
- A leading runner line such as `#!rsxtk csrun` stays first; `scripts/verify.ts` skips it.

## Notes for the reader (D87, owner 2026-12-31)

- When a program works around a quirk of a system, a CPU or a toolchain version, a comment at that spot tells the reader:
  `Note (<system, CPU or version>): <what happens and what the code does instead>`, for example
  `// Note (ARM, RISC-V): integer division by zero gives a value and never traps, so raise the signal x64 would.`
- Only for quirks a reader could trip over, and only facts that were checked. A fix for a new system or version adds its note
  in the same change, and a row in `KNOWN-ISSUES.md` (one row per quirk, linking an example); what a writer needs also goes
  in toolchains.md. Reproduce a quirk with a minimal program before stating it.

## Security (D99, owner 2027-01-01)

- Typed or file text is data: read it with a parser, never with `eval`, a shell or an import. If running text as code is the task,
  or a library can run code from the data it reads (pickle), add `Warning (security): <what can happen>` at the top of the file.
- C and C++: check every length and index that comes from input; end with an error message, not a crash.
- Network: https with the certificate checked, and only where the task is a download. No example installs software.
- Before adding a package, check that it is maintained and has no open security advisory.

## Licences and provenance (H49, owner 2026-12-18)

- Everything committed says whose it is: a clone redistributes it. Examples are GFDL 1.3 (`LICENSE`); `scripts/`
  is MIT, licensor Jon Marcum (`scripts/LICENSE`), and every script opens with `// SPDX-License-Identifier: MIT`.
- Third-party code goes in `THIRD-PARTY-NOTICES.md` with its licence text copied from the source, never from memory.
- A data file copied from elsewhere gets a line in a `PROVENANCE.md` beside it: source URL, version or date, licence.
  Own test inputs and program outputs need none. W16 and W17 add these for 01 and 03 as they finish each folder.
- `bun scripts/headers.ts` checks the script SPDX lines and the header of every file in complete folders; run it
  before each commit (it must print "all ... files hold"). No compiled binaries are committed.

## User-owned files (the main_py, main_rs and main_ts files that existed before the conversion)

- A `main_rs.rs` that is the `fn delta_bearing` template (outside AngleDifferenceBetweenTwoBearings), or a `main_ts.ts`
  holding the Ackermann C code, is a placeholder, not user-owned: replace it like a missing language (D17).
- Keep their algorithm and libraries. A formatting-only change so their output matches is allowed; report it.
- Rosetta Code behaviour is the standard (D5): when one gives results or ordering that differ from what the RC
  task specifies, fix it to the RC behaviour with the smallest change and report the fix.
- When one solves a different task entirely, report it to the owner instead of rewriting it.

## Network examples (D8)

- The folder keeps a saved copy of the page. Programs fetch live by default and read the saved copy with
  `--offline`, with `RC_OFFLINE=1` (verify always sets it), or when the fetch fails (a one-line note on stderr).
- `expected_output.txt` comes from the saved copy. WASM always reads the saved copy (no network in WASI p1).
- When the live site no longer serves usable data to scripts, the program parses only the saved page and says so.

## Categories

- Keep `07_SoftwareLicensing` as it is, though it holds one example (D1). Never fold or remove it.

## Scripts and disk

- Scripts are TypeScript run by Bun (`scripts/`). Python examples run through pixi, never a host Python.
- Build output lives in the work dir (`PLE_WORK_DIR`, see `scripts/lib/paths.ts`), never in the repository.
- C, C++ and Zig compile and run with `zig run` (D15); never build them to a separate exe. The Zig cache sits in
  the folder's build dir, so cleaning the folder removes it.
- A session sets `PLE_WORK_DIR` to its own scratch folder and runs `bun scripts/clean.ts <folder>` per finished
  folder, and `--all` at the end. Sub-agents work under the main session's scratch folder; their brief says so.
- Run `bun scripts/check-cmem.ts` at the end of every session.

## Git and the owner's commands

- Branching follows the workspace floor (branch, gate, `merge --no-ff`); this repository has no rule of its own.
- "commit", "push", "merge to main" and "release" mean what workspace tooling rule 12 says.
- The gate before a commit: `bun scripts/verify-all.ts` (every complete folder), or `bun scripts/verify.ts` on
  each folder the change touches when it touches only a few; every language `pass`.
- Text files are LF in the working tree too: write new files with LF, and convert a CRLF file before verifying it.
- Nothing is pushed unless the owner says so. The repository is public: no machine paths or personal data.
