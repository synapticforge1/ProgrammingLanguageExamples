# open-work.md — what is left to do

Covers: the categories still to convert, in the owner's order, and the open questions. Last verified 2027-01-01.
`bun scripts/status.ts` gives the live counts; finished categories are listed in `archive/progress.md`.

## Categories, least effort first (owner order, D12)

| ID | Category | Examples | Notes |
| --- | --- | --- | --- |
| M1 | 248 complete folders | 248 | Mojo backfill (D77): done 2026-12-18, every category gated 24/24 |
| H49 | committed files | - | Done 2026-12-18: licences, notices, PROVENANCE.md files, scripts/headers.ts (working-rules) |
| W17 | 01_Mathematics | 101 | Done 2026-12-31 on the Mac: 24/24 in every folder |
| E1 | 13 folders (01, 08, 20, 22, 31) | 13 | Extend thin demonstrations to the full task, in one later pass (owner, 2026-12-14); see below |
| N1 | category folders | 19 | Later (owner, 2026-12-16): renumber the categories to run in order without gaps; no renames until the owner says |
| P1 | every example folder | 384 | W8-W17 are done, so it can start when the owner says: faithfulPort/ and speedOptimized/ subfolders (D31); see below |
| B1 | `Benchmarks/Microbenchmarks-master` | 1 | Last, after P1 (owner, 2026-12-31): moved out of 33 into `Benchmarks/`; new numbers, posted in a markdown file per example; offline (D99) |
| G1 | `06_.../GUIandGraphics` | 4 | Owner, 2027-01-01: use the webview library in the examples of all languages, with `rsc/index.html` as the layout; see below |
| O1 | every example folder | 384 | Owner, 2027-01-01: after D99 and G1, review that all languages print the same; see below |
| S1 | `33_.../SpeedTest` | 4 | Speed tests in all languages (D94). Done 2027-01-01 on the Mac: NarcissisticNumbers, Runge-Kutta, GaussianElimination, PiDigits; see below |

## S1: speed tests (started 2026-12-31)

Each topic: a plain form, the same method tuned, and a restructured form, all with the same results. Any method or module that
measures faster is allowed, also outside the standard library (D96).
Left: run all four on Windows. PiDigits needs GMP there, and verify must pass its flags on to WSL (D98).

## G1: the webview library in all GUI examples (owner, 2027-01-01)

The owner asked whether Zed's GPUI could serve every language. It cannot: it has only a Rust interface and no HTML. The
`webview` C library can: a plain C interface, real HTML, on Windows (WebView2), macOS (WebKit) and Linux (WebKitGTK).
To settle first: which languages can load it, what the WASM and Grain programs do (no native libraries), and whether all
languages read `rsc/index.html` (today only py, rs and ts do in `_WindowCreation`).

## O1: the same output in every language (owner, 2027-01-01)

After the security fixes (D99) and the window examples (G1). Every language of an example must print the same. Examples with
random numbers are the exception: the fixed part of the output must be the same, and only the random values may differ.
verify already compares each program with `expected_output.txt`, so look first at what it lets through: `perLang` folders,
`expected_output.<lang>` files, exempt languages, and text that programs send to stderr because it changes per run.
Settle with the owner: folders where a difference is the point (AccuracyTests, D89).

## P1: faithfulPort and speedOptimized (owner, 2026-12-14; D31)

Starts only when every folder holds its faithful ports in all 24 languages. Then, in each example folder:
1. Move the faithful ports (the programs built from the Rosetta Code base) into a `faithfulPort/` subfolder.
2. Write a `speedOptimized/` subfolder: one program per language with the same output, not based on the Rosetta Code
   code, using everything the language offers to give the fastest time and the lowest RAM use.

The example of P1 (owner, 2026-12-31) is `33_.../SpeedTest/NarcissisticNumbers`; read its `reference/` folder and RESULTS.md before
starting. The slow and medium Python versions test every number, the fast one tries each combination of digits once, and the
programs' fourth search drops what cannot fit any more: Python up to 15 digits in 32 ms, not 868. Also useful, with their RESULTS.md:
`PiDigits` (GMP calls that change numbers in place, and another method) and `GaussianElimination` (library solvers).

Order of work in step 2 (owner, 2026-12-31): first choose the algorithm that best uses the language's strengths, so it may differ
from language to language; tune the code only after that. Tuning does not always make code faster, and a better-suited algorithm
often beats it. Measure each change, and keep only those that help.

To settle with the owner when P1 starts: where expected_output.txt, data files and ATTRIBUTION.md live; how verify
and the scripts find the subfolders; how time and peak RAM are measured and reported; how the owner's own files and
benchmarks (D19, D23) are handled.

Report layout (owner, 2026-12-18): one table, a row per example (and language), two column groups, Rosetta faithful
code and optimized code, each with Windows x86_64, Ubuntu x86_64 and Mac x86_64 columns holding "time, peak memory".
Markdown has no two-level headers, so the table is HTML inside the .md file (`colspan` for the groups) or generated by a
script from the measurements. Mac numbers need a Mac run; WSL is not native Ubuntu.

## E1: thin demonstrations (owner, 2026-12-14)

The owner chose to commit W9 as it passed and extend these later in one pass. Each change rewrites expected_output.txt
and all 24 programs in the folder, so run the full verify on each.

- `01_.../ZeckendorfArithmetic`: add the division the task asks for (owner, 2026-12-31).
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

## Open questions and checks

- RISC-V (D88): find which of the 24 toolchains, and Bun (which runs verify), have a linux-riscv64 build; then run verify there.
  A language without one needs the `not-on-<system>` status of D85.
- Full run on the Mac (2026-12-31): the finished folders outside 01 and 06 pass, except the Windows-only parts:
  `WriteToWindowsEventLog`, `MachineCode` (x64 bytes) and `UseAnotherLanguageToCallAFunction` (host.c); they need the
  `not-on-<system>` status or a port (D85).
- 06 on the Mac: not run in all languages (its programs open windows). Its C and C++ GUI programs, `TerminalControl_Dimensions`
  and `TerminalControl_PositionalRead` include `windows.h`, so they need a port or that status.
- Linux: every C and C++ program outside those compiles for riscv64-linux (`zig cc -target riscv64-linux-gnu`, 2026-12-31).
- `rsc/` rule (owner, 2026-12-31; working-rules.md): every finished folder follows it. Not inputs, so left in place: files
  programs write (plot.svg, morse.wav, .ppm), stdin.txt, 06 notes.txt, 03 docs/.
- C68 (workspace letter to loader-rs and wasmrt, 2026-12-14): universalWasmLoader.wasm and a Nu plugin, so Nu,
  WAT and Grain can load a .wasm library at run time; when answered, drop the D38 exemptions.
- Taken out of the `move-in` history on 2026-12-31 (owner approved): the Lenna photo (D84), and the Project Gutenberg lines in old
  versions of WordFrequency's book file (with the matching word counts). The old histories stay in the local branches
  `backup/move-in-before-photo-removal` and `backup/move-in-before-gutenberg-removal`: never push them, and never use
  `git push --all`. Delete them when the owner says.
- TypeScript ported from Deno to Bun on 2026-12-31 (D92), to be run on Windows: MachineCode, WriteToWindowsEventLog, OpenGL,
  WindowManagement and TerminalControl_PositionalRead's console branch. So far checked by type and, except the last, against stand-in
  libraries. _WindowCreation, _Menu_Graphical and _UserInput_Graphical pass on the Mac with real windows; not run elsewhere.
- `StackTraces` in C3: `expected_output.c3.txt` got new line numbers on 2026-12-31 (+3, for an added comment); not rerun on Windows.
- Windows, after D99: run the four GUI folders in Rust (new tao and wry; only compiled for Windows so far, WindowManagement included) and
  the changed C programs. `git grep -l "Changed (D99)"` lists them.
- `MachineCode` asks for memory that is writable and executable at once, which antivirus programs distrust. Cleaner: write the bytes
  first, then make the memory executable and read-only. Needs a Windows machine to test; not started. D40 still holds.
