# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2026-12-09.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| M1 | 248 complete folders | 248 | Mojo backfill (D77, owner 2026-12-16), category by category in waves, before W16 |
| H49 | committed files | - | Letter H49, after M1 (owner, 2026-12-16): data-file provenance, scripts/ headers, audit |
| W16 | 03_FilesAndDataFormats | 25 | File I/O, JSON, XML, XPath in every language |
| W17 | 01_Mathematics | 101 | Seven sub-categories |
| E1 | 12 folders (08, 20, 22, 31) | 12 | Extend thin demonstrations to the full task, in one later pass (owner, 2026-12-14); see below |
| N1 | category folders | 19 | Later (owner, 2026-12-16): renumber the categories to run in order without gaps; no renames until the owner says |
| P1 | every example folder | 367 | Not before W8-W17 are all done: faithfulPort/ and speedOptimized/ subfolders (D31); see below |


## P1: faithfulPort and speedOptimized (owner, 2026-12-14; D31)

Starts only when every folder holds its faithful ports in all 24 languages. Then, in each example folder:
1. Move the faithful ports (the programs built from the Rosetta Code base) into a `faithfulPort/` subfolder.
2. Write a `speedOptimized/` subfolder: one program per language with the same output, not based on the Rosetta Code
   code, using everything the language offers to give the fastest time and the lowest RAM use.

To settle with the owner when P1 starts: where expected_output.txt, data files and ATTRIBUTION.md live; how verify
and the scripts find the subfolders; how time and peak RAM are measured and reported; how the owner's own files and
benchmarks (D19, D23) are handled.

## E1: thin demonstrations (owner, 2026-12-14)

The owner chose to commit W9 as it passed and extend these later in one pass. Each change rewrites expected_output.txt
and all 24 programs in the folder, so run the full verify on each.

- `08_.../Arrays`: prints only "2"; add a fixed-length array and element reads and writes.
- `08_.../AssociativeArray_Creation`: add a lookup, an update and a missing-key check.
- `08_.../ArrayLength`: use the task's apple/orange array instead of foo/bar/baz/biff.
- `08_.../CreateATwo-DimensionalArrayAtRuntime`: write and print one element, then free the array.
- `08_.../RemoveDuplicateElements`: print a "before" line.
- `08_.../MultidimensionalArray`: add the task's 4-D array (2x3x4x5) with set, get, set, get.
- `08_.../DijkstrasAlgorithm`: add the a-to-f path (`['a', 'c', 'f']`) and the costs (26, 11).
- `22_.../VariableLengthQuantity`: add the optional "Sent byte" lines.
- `20_.../HellmanKeyExchange` (original example): print the public keys (8 and 19) and a "secrets match" line.
- `20_.../PlayFairCipher`: add the no-Q case (the task lets the user choose) and a "Plain text" line.
- `20_.../SubstitutionCipher`: the task encrypts and decrypts a file; the programs use an in-memory string.
- `31_.../ArithmeticEvaluation` (D57): add task expressions with division and nesting; rewrite Kotlin (RC regex
  rewriter) as an AST evaluator.

## H49: attribution for everything committed (workspace letter, 2026-12-11)

After M1 (owner, 2026-12-16). Provenance notes for data files: _Base64EncodeData/favicon.ico, SHA-256-MerkleTree/title.png,
the .png and .mod files in 01, SpeedTest/Microbenchmarks-master (a third-party project: check its license). No compiled
binaries are committed. Give scripts/ the header, extend the header audit, record the rule, answer in the letter.

## Open questions and checks

- Later cleanup: `07_.../TextProcessing_MaxLicensesInUse` has `mlijobs.txt` and an identical `rsc/mlijobs.txt` (the
  owner's py/rs/ts read the latter). The owner chose to keep both for now (2026-12-09).
- C68 (workspace letter to loader-rs and wasmrt, 2026-12-14): universalWasmLoader.wasm and a Nu plugin, so Nu,
  WAT and Grain can load a .wasm library at run time; when answered, drop the D38 exemptions.
