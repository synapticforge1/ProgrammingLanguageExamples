# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2026-12-09.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| W8 | 22_EncodingAndCompression | 13 | Bit manipulation |
| W9 | 08_DataStructures | 20 | Generic containers in C, WAT and Nu |
| W10 | 20_Cryptography | 13 | Longest code on average |
| W11 | 32_OSSystemAndInterop | 9 | FFI, machine code, Windows event log: needs owner decisions on scope |
| W12 | 02_StringsAndText | 24 | Unicode handling differs per language |
| W13 | 31_InterpretersParsersAndVMs | 11 | Large programs (compiler, Turing machine, REPL) |
| W14 | 06_UserInterface | 24 | Terminal control, GUI, OpenGL, audio: needs owner decisions on what "done" means |
| W15 | 30_ProgrammingLanguageComponents | 35 | Feature-specific; many languages lack RC solutions |
| W16 | 03_FilesAndDataFormats | 25 | File I/O, JSON, XML, XPath in every language |
| W17 | 01_Mathematics | 101 | Seven sub-categories |
| P1 | every example folder | 367 | Not before W8-W17 are all done: faithfulPort/ and speedOptimized/ subfolders (D31); see below |


## P1: faithfulPort and speedOptimized (owner, 2026-12-14; D31)

Starts only when every folder holds its faithful ports in all 25 languages. Then, in each example folder:
1. Move the faithful ports (the programs built from the Rosetta Code base) into a `faithfulPort/` subfolder.
2. Write a `speedOptimized/` subfolder: one program per language with the same output, not based on the Rosetta Code
   code, using everything the language offers to give the fastest time and the lowest RAM use.

To settle with the owner when P1 starts: where expected_output.txt, data files and ATTRIBUTION.md live; how verify
and the scripts find the subfolders; how time and peak RAM are measured and reported; how the owner's own files and
benchmarks (D19, D23) are handled.

## Open questions and checks

- Later cleanup: `07_.../TextProcessing_MaxLicensesInUse` has `mlijobs.txt` and an identical `rsc/mlijobs.txt` (the
  owner's py/rs/ts read the latter). The owner chose to keep both for now (2026-12-09).
- Q3. W11 and W14: which languages and examples count as complete when a task cannot be done (GUI in WASM, FFI).
