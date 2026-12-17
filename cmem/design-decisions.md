# design-decisions.md — the owner's decisions and their reasons

Covers: every recorded decision, newest last, with its ID, date and reason. Last verified 2026-12-09.
The rules these produce are stated in working-rules.md; this file says why.

- **D1 (2026-12-08): keep `07_SoftwareLicensing`.** Proposed for folding into text processing during the category
  reorganization; the owner said it "is there for a reason".
- **D2 (2026-12-08): the category reorganization.** The owner approved a full reorganization into numbered
  categories (01 to 40). Attribution to Rosetta Code (GFDL 1.3) is in the root and per-folder ATTRIBUTION.md.
- **D3 (2026-12-08): 18 languages, `main_<lang>.<ext>`.** First 15 languages, then Julia, Nu and Vala the same day.
  The canonical file per language is `main_<lang>.<ext>` (owner: "the intended base file ... is main_py.py").
- **D4 (2026-12-08): real sourcing.** Rosetta Code code is the starting point wherever it exists. Sub-agents had
  generated languages from shared skeletons and labelled them "Based on RC"; the owner chose to rework them.
- **D5 (2026-12-08): Rosetta Code behaviour is the standard.** A user-owned file whose results differ from the RC task
  (NaturalSorting `main_ts.ts` used localeCompare) is fixed to the RC behaviour without asking, and reported.
- **D6 (2026-12-08): WASM is hand-written WAT.** An earlier plan compiled WASM from Rust; the owner reversed it:
  "we want wasm .wat files no rust translations".
- **D7 (2026-12-08): pilot first.** `10_SortingAndSearching` (44 folders) was done and reviewed before scaling up.
  User-owned file changes there were kept (SortNumbersLexicographically, StreamMerge, TopologicalSort, SortStability),
  and the RankingMethods `main_py`/`main_ts` bug fixes were approved.
- **D8 (2026-12-08): network examples run offline too.** Live fetch with a saved-page fallback (`--offline`,
  `RC_OFFLINE=1`, fetch failure). time.gov serves no time to scripts (403); Web scraping uses timeanddate.com's UTC
  page. Yahoo answers scripts with bot checks, so Yahoo search parses only hand-made sample pages.
- **D9 (2026-12-08): unreachable Rosetta Code pages.** RC serves a bot-check page after bulk fetching; the browser
  route could not return URL-heavy text. The owner chose to write those files from the task description
  (folder 40), with a header that says so, rather than wait.
- **D10 (2026-12-08): disk use.** The owner does not want the drive filled by build output: clean per finished
  folder, including sub-agents' work and the WSL `/tmp` binaries. The `.tk` build caches (about 7.9 GB) were deleted.
- **D11 (2026-12-09): the move into this repository.** From the old examples folder: copied and hash-verified; the
  owner approved deleting the old folder; it is deleted from a session in this repository, since a session
  whose working directory is the old folder is refused by a safety check. Build output (compiled programs, `target`, a compiled Julia app, `.vscode`) was left behind.
  The reorganization's undo log, which holds drive paths, went to `cmem/local/`. The workspace rules apply from here.
- **D12 (2026-12-09): the order of the remaining categories** is least effort first (open-work.md).
- **D13 (2026-12-09): tasks whose point is a failure (Assertions).** verify needs exit 0 and fixed output, and a
  failed assertion aborts. The owner chose: assert the passing case (x == 42) and print one fixed line; the failing
  assert stays as a comment showing what failure looks like. Applies to the user-owned files too.
- **D14 (2026-12-09): tasks that ask for a test library (Test a function).** Test runners need extra files and
  per-language runners that verify does not have. The owner chose plain asserts in one runnable file per language,
  printing a fixed summary line; the header notes that the task asks for a test library.
- **D15 (2026-12-09): C, C++ and Zig run through `zig run`.** The endpoint protection agent scans each new exe and
  refuses one that is replaced or deleted before it has scanned it; a gcc-built exe was refused, then its path.
  The owner set `zig run` as the standard for these three languages: the exe stays in the Zig cache, which is
  inside the folder's build dir, and `scripts/clean.ts <folder>` removes it when the folder is finished.
- **D16 (2026-12-09): plotting tasks write an SVG file.** A window cannot be verified. The owner chose: every
  language writes the same `plot.svg` into the folder from the task's data (integer arithmetic, so the text is
  identical) and prints a fixed confirmation line; the user's GUI plot programs are changed to do the same.
- **D17 (2026-12-09): template placeholders under user-owned names.** 86 `main_rs.rs` files are the "delta bearing"
  program (`fn delta_bearing`, from Angle difference between two bearings) and 63 `main_ts.ts` files are the
  pasted Ackermann C code. The owner ruled them placeholders: such a file is replaced like a missing language,
  with the normal header. The bearing program stays the user's own in `AngleDifferenceBetweenTwoBearings`.
- **D18 (2026-12-09): timing tasks (folder 33).** Timings differ on every run. The owner chose: each program
  prints only what is the same every run (results and a fixed line) on stdout, and the measured times go to
  stderr, which verify ignores. These folders get a normal `expected_output.txt` and pass like any other.
- **D19 (2026-12-09): the owner's own benchmarks (`33_ConcurrencyAndPerformance/_SpeedTest`).** Not Rosetta Code
  tasks, so no ATTRIBUTION.md; they get all 18 languages under D18. Looping still builds the 1,000,000-number
  string but prints a short summary of it, not the string (about 6.9 MB). Calc_N keeps its n values. The
  `SpeedTest` archive folder (no `main_` files) stays as it is. Header line 1: `Original benchmark from this
  collection (not a Rosetta Code task): <name>`; line 2 as usual, from main_py.py or "Existing ... version".
- **D20 (2026-12-09): per-folder verify exceptions.** `_SpeedTest/_Calc_N` keeps n = 100..600 (about 1e11 steps).
  The owner chose exceptions over a smaller workload: `scripts/lib/exceptions.ts` gives that folder a 300 s timeout
  (WASM, which has no threads, takes about 143 s) and exempts Nu, whose interpreter would take hours. verify reports
  an exempt language as `exempt`, which counts as passing. Any new exception needs the owner's approval. The folder's
  stale compiled `main_ts.js` was deleted on the owner's word.
- **D21 (2026-12-09): the Dinesman/Dijkstra mix-up.** `15_.../DijkstrasMultiple-DwellingProblem` was linked to
  Dinesman's multiple-dwelling problem, but the user's main_py/rs/ts (and the old c/py/rs copies) solved Dijkstra's
  shortest path. The owner chose to split it: the folder became `DinesmansMultiple-DwellingProblem` (all 18 written
  for Dinesman), and the Dijkstra files moved to a new `08_DataStructures/DijkstrasAlgorithm` (its own
  ATTRIBUTION.md and a row in the root ATTRIBUTION.md, 357 folders), to be done with W9.
- **D22 (2026-12-09): SuperpermutationMinimisation gets a 480 s timeout** (`scripts/lib/exceptions.ts`). Nu takes
  about 6.5 min (two algorithms score about 12.7 million permutations each at N = 7). The owner chose a longer
  timeout over an exemption, so Nu is still checked; the gate takes about 7 minutes longer.
- **D23 (2026-12-09): W7 data and the miniMiner demo.** SHA-256-MerkleTree: the user's files hashed a built-in
  sentence in 1 MB blocks (a single SHA-256). The owner chose to add the task's `title.png` (22 KB; rosettacode.org
  no longer serves it, so it came from the Internet Archive's 2019 copy, whose Merkle root in 1024-byte blocks is the
  task's a4f902cf...5c2c); with no argument the programs read it. `miniMiner` (the owner's proof-of-work demo, not
  an RC task) is converted like D19, header line 1 `Original example from this collection (not a Rosetta Code task): miniMiner`.
- **D24 (2026-12-09): the SHA-1 vault.** `21_.../SHA-1`'s user files were a "vault" (SHA-1 of a key as an XOR
  mask over a message), not the SHA-1 task. The owner chose to split it like D21: the files moved to
  `20_Cryptography/SHA1Vault`, an original example (no ATTRIBUTION.md; listed in the root ATTRIBUTION.md's
  "not derived" table), done with W10; SHA-1 gets all 18 languages from the RC task.
- **D25 (2026-12-09): miniMiner gets a 240 s timeout** (`scripts/lib/exceptions.ts`). verify builds V without
  `-prod`, so V's sha256 is slow (about 93 s for the 8.3 million double hashes); the owner chose a longer timeout
  over `-prod` builds or a hand-written V SHA-256. `scripts/cleanup.ts` now keeps a source file a main_ file names
  (miniMiner's `worker.ts`).
- **D26 (2026-12-09): 24 languages.** The owner added C3, Odin, D (LDC), F# script, AssemblyScript and Grain
  (keys c3, odin, d, fsx, as, grain; `LANG_FILES` in `scripts/lib/paths.ts`). AssemblyScript and its WASI shim were
  installed with bun into a tools folder outside the repository, on the owner's word. The owner chose to add the six
  to the 92 finished folders first (R1), category by category, before W8; until then status counts 0 complete.
  New-language files follow the same rules (R1-R7, headers); AssemblyScript and Grain run as WASI under wasmtime.
- **D27 (2026-12-09): TinyGo, a 25th language with no file of its own.** Key `tinygo`: verify builds `main_tinygo.go`
  if the folder has one, else `main_go.go` (`LANG_FALLBACK` and `langFile` in `scripts/lib/paths.ts`; status and
  verify-all count it the same way). A folder gets a `main_tinygo.go` only where TinyGo cannot build or run its
  `main_go.go`. Before deciding, all 92 finished folders' main_go.go passed under TinyGo 0.45 (Calc_N in 101 s, inside its
  300 s limit). The owner chose this over a separate file in every folder.
- **D28 (2026-12-09): verify isolates .NET 11 from other .NET installs.** A scoop update of dotnet-sdk-lts set the
  user variables DOTNET_ROOT and MSBuildSDKsPath to its SDK 10, so `dotnet11 build` failed with NETSDK1045 in every
  folder. The owner chose an override in verify over changing the machine's variables: for `dotnet11` steps verify
  removes both and sets DOTNET_ROOT to the .NET 11 SDK (`DOTNET11_ROOT` in `scripts/lib/paths.ts`, overridable by
  PLE_DOTNET11_ROOT).
- **D29 (2026-12-09): no expected_output.txt is a failure; JRMHybridSort converted like D19.** verify passed a folder
  with no expected_output.txt, so `10_.../JRMHybridSort` (the owner's benchmark, timings only) was never checked.
  The owner chose: verify reports such a folder as "no-expected" (a failure) unless `scripts/lib/exceptions.ts` gives
  a `noExpected` reason; and JRMHybridSort is converted like D19: timings to stderr, shared minstd data (state 1,
  `state * 48271 mod 2147483647`, value `state mod (size + 1)`), and per scenario and size a sorted/sum/min/max line.
- **D30 (2026-12-11): C# and F# on .NET 10 LTS.** Scoop's dotnet-sdk app (.NET 11) was removed from the machine, so
  `dotnet11` failed and C# could not run anywhere. The owner chose .NET 10 over reinstalling .NET 11: verify runs
  dotnet-sdk-lts's `dotnet.exe` (SDK 10.0.405) for cs and fsx, keeping D28's variable override. On 2026-12-11 every
  main_cs of the 92 finished folders and every main_fsx written so far passed on it unchanged.
- **D31 (2026-12-14): faithful ports, then speed-optimized versions (P1).** The owner added a final phase: once every
  faithful port from the Rosetta Code base is done, each example folder gets a `faithfulPort/` subfolder holding
  those programs and a `speedOptimized/` subfolder with a new version per language that gives the same results, not
  based on the RC code, using all of the language's capabilities for the fastest time and lowest RAM use. Not to
  start before W8-W17 are finished. Details in open-work.md (P1).
- **D32 (2026-12-14): MorseCode writes a WAV file.** Sound on a device cannot be verified, and the user's py needs
  sounddevice (not installable by verify). The owner chose, as D16 does for plots: every language prints the message
  and its Morse codes (main_py.py's table, `.` = `.-.-.-`), writes the same `morse.wav` into the folder (1280 Hz, 50 ms
  element, 44100 Hz, 16-bit mono, integer arithmetic) and prints its size and a byte checksum so verify compares it.
  The user's py, rs and ts files change to do the same; nothing plays.
- **D33 (2026-12-14): URL decoding and encoding test the task's cases.** The user's py tested one string. The owner
  chose: URL-Decoding adds the task's `google.com/search?q=%60Abdu%27l-Bah%C3%A1` (UTF-8 out) and `%25%32%35` (one
  pass, gives `%25`); URL-Encoding adds one string with reserved characters, `+` and UTF-8 bytes. The user's py, rs
  and ts files change to print them too.
- **D34 (2026-12-14): Base64 encode data uses a saved favicon.ico.** rosettacode.org answers scripts with 403, so the
  user's live-fetch programs printed only an error. The owner chose the Internet Archive's copy (2015 and 2018 copies
  identical; 3,638 bytes; its base64 matches every excerpt on the RC pages), saved as `favicon.ico` in the folder.
  Every language encodes that file; the user's py, rs and ts keep the live fetch and read the file offline (D8).
- **D35 (2026-12-14): RSA code is rewritten to the task.** The user's py, rs and ts in `20_.../RSA-Encryption` used
  crypto libraries, a random 2048-bit key and OAEP padding (different every run), while the task says "do not call a
  library" and gives a fixed key. The owner chose to rewrite all three to the RC task on its key, each with a
  "Changed (D35)" header line; the library versions stay in git history.
- **D36 (2026-12-14): One-time pad is a fixed demo on the task's pad.** The user's py and ts were interactive menu
  programs with random pads (py also crashed on three options), and rs was empty. The owner chose to rewrite them as a
  fixed demo: the task's Wikipedia example pad (7 lines, first 2 used) is saved in the folder, and every language
  encrypts and decrypts a fixed message with the next unused line and marks it used, working on a temporary copy so
  the saved pad never changes. Each rewritten file has a "Changed (D36)" line; the menu versions stay in git history.
- **D37 (2026-12-14): Use another language to call a function goes through a separate C host.** One C program
  (`host.c`, built with zig cc) calls each language's `Query`, which runs as its own process and returns the result
  over stdin/stdout. The owner chose one method for all 25 languages over in-process linking; headers say so.
- **D38 (2026-12-14): Call a function in a shared library: WASM, AssemblyScript, Grain and Nu are exempt** (WASI
  cannot load native libraries; Nu has no FFI). The other 21 load a small C library built from the folder.
- **D39 (2026-12-14): Write to Windows event log writes real entries.** 22 languages write one Application-log
  entry per run under a standard source (no administrator rights) and print a fixed confirmation; WASM,
  AssemblyScript and Grain are exempt (no Win32 or processes under WASI).
- **D40 (2026-12-14): Machine code runs x64 bytes.** 21 languages put x64 bytes that add two ints into executable
  memory and call them (7 + 12 = 19); WASM, AssemblyScript, Grain and Nu are exempt. If the antivirus blocks
  executable memory, stop and report; never work around it.
- **D41 (2026-12-14): Program termination exits early with status 0.** Each program prints, runs its cleanup
  (exit handler or deferred code) and exits early with 0, so code after the exit never prints; verify is unchanged.
- **D42 (2026-12-15): Executable library is one file per language holding both parts.** Each language allows one
  main_ file, so main_<lang> holds the hailstone "library" functions and the client: it prints the library's own demo
  (27's sequence, the longest under 100,000) and then the most common length under 100,000. main_py keeps importing
  hailstone_lib.py and gains the demo lines; headers explain the single-file form.
- **D43 (2026-12-15): System time prints the time on stderr.** Like D18: each program reads the system time, prints it
  on stderr (verify ignores stderr), and prints a computed check line on stdout.
- **D44 (2026-12-15): Unix ls lists the example folder itself.** main_py lists `.`, sorted by byte order; every
  language does the same. expected_output.txt is written after cleanup and must be updated when the folder's files change.
- **D45 (2026-12-15): verify gets per-folder prebuild and host options.** `scripts/lib/exceptions.ts` can give a
  folder `prebuild` commands (run once before any language; `{build}` is its build dir, which programs get as
  EXAMPLE_BUILD_DIR) and a `host` prefix for each language's run step. CallFunctionFromSharedLibrary builds
  fakeimglib.c as a DLL and a Linux .so (Swift, Vala); UseAnotherLanguageToCallAFunction builds host.c and runs every
  language under it (D37). cleanup.ts keeps the sources a prebuild names.
- **D46 (2026-12-15): WSL interop is on.** Swift and Vala run inside WSL, which could not start Windows programs, so
  they could not write the event log (D39). The owner chose to enable interop in Ubuntu's `/etc/wsl.conf` over
  exempting them; Swift and Vala start powershell.exe through it (machine details in local/environment.md).
- **D47 (2026-12-15): String comparison drops Python's type and identity lines.** The user's py printed each value's
  `<class ...>` and `is`/`is not` results, which other languages cannot print honestly. The owner chose to keep only
  the comparison lines for the same value pairs; main_py, rs and ts change to match.
- **D48 (2026-12-15): String length follows the task.** The user's py printed only the byte length of "Hello, World!".
  Every language prints the byte and character (code point) lengths of "Hello, World!", "møøse" and
  "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"; main_py, rs and ts change to match.
- **D49 (2026-12-15): StringAppend's extra main_notypes_ts.ts is deleted** (no language key used it); it stays in
  git history.
- **D50 (2026-12-15): Strip control codes prints both results.** The user's py printed only the combined result
  (controls and extended characters stripped). The owner chose the task's two results: controls stripped, then
  controls and extended characters stripped; main_py, rs and ts change to match.
- **D51 (2026-12-15): Strip block comments keeps the nested sample.** The user's py also strips a nested-comment
  sample, which the RC solutions in C, C++, C#, D, Go, Java, Kotlin, Swift and V cannot do. The owner chose to keep
  the sample: those nine are ported from main_py's recursive method (an exception to R1), and their headers say why.
- **D52 (2026-12-15): SearchAParagraphsText keeps only rsc/Traceback.txt.** The top-level Traceback.txt was an
  identical copy; it was deleted (git history keeps it).
- **D53 (2026-12-15): Compiler is a step of its own (W13b).** `31_.../Compiler` holds eight RC tasks as stage
  subfolders (preprocessor to VM) with shared .t test programs, about 200 large programs in 25 languages. The owner
  chose to do W13's other ten folders first; in W13b each stage subfolder becomes an example folder of its own
  (status and verify see eight), done in pipeline order.
- **D54 (2026-12-15): Interactive programming defines and calls f.** Compiled languages have no REPL, so every
  language defines f(a, b, sep) and prints f("Rosetta", "Code", ":") (Rosetta::Code); a header comment shows how to
  start that language's REPL, or says it has none.
- **D55 (2026-12-15): Runtime evaluation uses a small evaluator where there is no eval.** Languages with a built-in
  eval use it; the others parse and evaluate the expression string at run time with a small evaluator for the
  operators used, and the header says the language has no eval.
- **D56 (2026-12-15): RPN to infix prints the stack trace.** The task asks to show how the stack changes per token;
  the user's py had the trace only in its doctest (VERBOSE=False). The owner chose to print main_py's TOKEN/STACK
  trace in every language; main_py runs with VERBOSE=True (Changed line).
- **D57 (2026-12-15): Arithmetic evaluation joins E1.** The user's py tests one expression, (1+3)*7, with no
  division, and the RC JS and Kotlin solutions kept under R1 rewrite strings with regexes instead of building an AST.
  The owner chose to commit it as it is; E1 adds expressions with division and replaces JS and Kotlin with AST
  evaluators (transliterated; headers say why).
- **D58 (2026-12-15): UniversalTuringMachinevb.vb is deleted.** It was a copy of the Ackermann C template that no
  language key used; git history keeps it.
- **D59 (2026-12-15): how the Compiler stages became example folders (D53).** Each `Compiler/Compiler_0N_*`
  folder has its own ATTRIBUTION.md naming its one task. The root ATTRIBUTION.md has eight rows, and
  Compiler/ATTRIBUTION.md is gone. main_C.C was renamed main_c.c. The shared `.t` programs stay in Compiler/ as a
  test corpus. Each stage folder holds `input.txt`, the example input from its RC task page, and any file the
  example includes. Every program reads argv[1] when given, otherwise `input.txt`. expected_output.txt is the
  task page's example output. For user files the change is that default (header `Changed (D59): ...`).
- **D60 (2026-12-15): Compiler_05_SyntaxVerifier does not keep the RC Go, Java, Julia, JS and Rust code.** Each
  prints its own format, and several give wrong answers on the task grammar. All 25 languages run main_c's
  recursive descent; the five headers say why. An exception to R1, like D51.
- **D61 (2026-12-15): Compiler_01_Preprocessor's main_c.c, a skeleton with empty functions, is completed** from
  main_py's rules. It keeps the owner's Token struct, names and function names; the header says so.
- **D62 (2026-12-15): Compiler_02_FileInclusionPreprocessor uses a made-up example** (the task page has none):
  input.txt includes defs.txt and more.txt with `include("file")`, the syntax of the owner's files and the RC
  Julia solution.
- **D63 (2026-12-15): Q3 answered: a language that cannot do a task is skipped until a way exists** (a GUI in
  WASM, for example). The skip is an `exempt` entry in `scripts/lib/exceptions.ts` with the reason, as in D38;
  the folder counts as complete when every other language passes. Exemptions are revisited when a toolchain gains
  a way to do the task. W14 asks the owner before exempting, folder group by folder group.
- **D64 (2026-12-15): input tasks get fixtures from verify.** exceptions.ts has `args` (added to the run step; C,
  C++, Zig, C#, C3, F# and Nu get a `--` first, and in WSL they join the bash line) and `stdin` (a file in the
  folder fed to the run step). Command-LineArguments runs with the RC task's `-c "alpha beta" -h "gamma"`;
  Menu_text and UserInput_text read stdin.txt; TakeNotesOnTheCommandLine runs with no arguments and prints a
  committed notes.txt. Programs keep their real argument and keyboard code.
- **D65 (2026-12-15): terminal-control tasks write ANSI escape codes, with no curses and no waits.** Every language
  writes the same bytes, and expected_output.txt holds them. A task that asks the terminal something (dimensions,
  positional read) prints a fixed fallback when stdout is not a console.
- **D66 (2026-12-15): MusicalScale writes the C major scale to a WAV file** in the build dir (EXAMPLE_BUILD_DIR)
  and prints the notes and the sample count. **WriteLanguageNameIn3DASCII prints one hard-coded piece of 3D art**,
  the same in every language, with no network.
- **D67 (2026-12-15): GUI tasks open a real window that closes itself** after about a second and print check lines.
  Languages with no way to open a window are exempt (D63); the exempt list is shown to the owner before it is
  applied.
- **D68 (2026-12-15): the owner's toga apps run with uv.** toga is on PyPI only, not conda-forge. A folder with
  `pyUv` in exceptions.ts runs main_py with `pixi exec --spec uv uv run --script`, which reads the PEP 723 block
  (PyPI packages, requires-python); caches live in the work dir. Used by the four toga GUI folders.
- **D69 (2026-12-15): GUI exemptions.** Nu, WASM, AssemblyScript and Grain are exempt in the five GUI folders (WASI
  has no windows; Nu has no FFI). Swift and Vala are exempt in WindowManagement only: WSLg's window manager ignores
  minimize and move requests, so those read-backs cannot match. Revisit as D63 says.
- **D70 (2026-12-15): W14 keeps the replaced RC solutions** (an exception to R1, like D60), each header saying why:
  3D ASCII Go, Java, Kotlin, C#, D, F# (font renderers that cannot draw the shared art); OpenGL Rust, JS, Julia, D;
  WindowCreation C, C++, Go, Julia, Odin, D; WindowManagement Go, Julia (libraries this collection lacks: SDL, GTK,
  Qt, GLUT, glutin, Makie, dglut, a browser); Menu_Graphical, all (RC's Menu task is a text menu).
- **D71 (2026-12-15): MusicalScale's rsc/ (play_sounds.py, sound_data.bin) is deleted**; main_rs writes a WAV (D66).
