# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2026-12-09.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| R1 | the finished categories (10, 12, 15, 21, 33, 40; 04, 05, 07 done) | 52 | Add the 6 new languages (D26), category by category; the gate runs TinyGo too (D27); see below |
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

R1 in `10_SortingAndSearching`: 32 of 44 folders done (committed). Left, in folder order: the SortingAlgorithms_
folders PancakeSort, PatienceSort, PermutationSort, QuickSort, RadixSort, SelectionSort, ShellSort, SleepSort,
StoogeSort, StrandSort, then StreamMerge and TopologicalSort. SleepSort: AssemblyScript and Grain have no threads
under WASI; use a single-threaded timer loop, say so in the header and report it as a compromise.

## Open questions and checks

- Later cleanup: `07_.../TextProcessing_MaxLicensesInUse` has `mlijobs.txt` and an identical `rsc/mlijobs.txt` (the
  owner's py/rs/ts read the latter). The owner chose to keep both for now (2026-12-09).
- Q3. W11 and W14: which languages and examples count as complete when a task cannot be done (GUI in WASM, FFI).
