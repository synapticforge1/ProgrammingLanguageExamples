# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2026-12-09.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| W13b | 31_.../Compiler | 8 | Eight stage subfolders become example folders (D53); in pipeline order, shared .t tests |
| W14 | 06_UserInterface | 24 | Terminal control, GUI, OpenGL, audio: needs owner decisions on what "done" means |
| W15 | 30_ProgrammingLanguageComponents | 35 | Feature-specific; many languages lack RC solutions |
| W16 | 03_FilesAndDataFormats | 25 | File I/O, JSON, XML, XPath in every language |
| W17 | 01_Mathematics | 101 | Seven sub-categories |
| E1 | 12 folders (08, 20, 22, 31) | 12 | Extend thin demonstrations to the full task, in one later pass (owner, 2026-12-14); see below |
| P1 | every example folder | 367 | Not before W8-W17 are all done: faithfulPort/ and speedOptimized/ subfolders (D31); see below |


## P1: faithfulPort and speedOptimized (owner, 2026-12-14; D31)

Starts only when every folder holds its faithful ports in all 25 languages. Then, in each example folder:
1. Move the faithful ports (the programs built from the Rosetta Code base) into a `faithfulPort/` subfolder.
2. Write a `speedOptimized/` subfolder: one program per language with the same output, not based on the Rosetta Code
   code, using everything the language offers to give the fastest time and the lowest RAM use.

To settle with the owner when P1 starts: where expected_output.txt, data files and ATTRIBUTION.md live; how verify
and the scripts find the subfolders; how time and peak RAM are measured and reported; how the owner's own files and
benchmarks (D19, D23) are handled.

## E1: thin demonstrations (owner, 2026-12-14)

The owner chose to commit W9 as it passed and extend these later in one pass. Each change rewrites expected_output.txt
and all 25 programs in the folder, so run the full verify on each.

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
- `31_.../ArithmeticEvaluation` (D57): add task expressions with division and nesting; rewrite JS and Kotlin (RC regex
  rewriters) as AST evaluators.

## Open questions and checks

- Later cleanup: `07_.../TextProcessing_MaxLicensesInUse` has `mlijobs.txt` and an identical `rsc/mlijobs.txt` (the
  owner's py/rs/ts read the latter). The owner chose to keep both for now (2026-12-09).
- C68 (workspace letter to loader-rs and wasmrt, 2026-12-14): universalWasmLoader.wasm and a Nu plugin, so Nu,
  WAT, AssemblyScript and Grain can load a .wasm library at run time; when answered, drop the D38 exemptions.
- Q3. W14: which languages and examples count as complete when a task cannot be done (GUI in WASM). W11 was settled
  by D37-D46.
