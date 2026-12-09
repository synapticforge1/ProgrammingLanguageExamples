# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2026-12-09.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| W1 | 07_SoftwareLicensing | 1 | Keep as it is (D1) |
| W2 | 05_CodeQualityAndVerification | 2 | |
| W3 | 04_ReportComponents | 5 | HTML tables, a stem-and-leaf plot, a tree display, a plot |
| W4 | 33_ConcurrencyAndPerformance | 5 | Timings vary: needs a comparison rule; threads limited in WASM |
| W5 | 15_CombinatoricsAndPuzzles | 10 | Pure logic, fixed output |
| W6 | 12_TextProcessingAndWordGames | 13 | Word lists are in the folders |
| W7 | 21_HashingChecksumsAndValidation | 9 | MD5, SHA, CRC by hand where there is no library (WAT) |
| W8 | 22_EncodingAndCompression | 13 | Bit manipulation |
| W9 | 08_DataStructures | 19 | Generic containers in C, WAT and Nu |
| W10 | 20_Cryptography | 12 | Longest code on average |
| W11 | 32_OSSystemAndInterop | 9 | FFI, machine code, Windows event log: needs owner decisions on scope |
| W12 | 02_StringsAndText | 24 | Unicode handling differs per language |
| W13 | 31_InterpretersParsersAndVMs | 11 | Large programs (compiler, Turing machine, REPL) |
| W14 | 06_UserInterface | 24 | Terminal control, GUI, OpenGL, audio: needs owner decisions on what "done" means |
| W15 | 30_ProgrammingLanguageComponents | 35 | Feature-specific; many languages lack RC solutions |
| W16 | 03_FilesAndDataFormats | 25 | File I/O, JSON, XML, XPath in every language |
| W17 | 01_Mathematics | 101 | Seven sub-categories |

## Open questions and checks

- Q1. Rosetta Code fetching was blocked by its bot check on 2026-12-08; check `bun scripts/rcfetch.ts` before W1.
- Q2. W4: how timing benchmarks are judged (no `expected_output.txt`; deterministic parts only?).
- Q3. W11 and W14: which languages and examples count as complete when a task cannot be done (GUI in WASM, FFI).
