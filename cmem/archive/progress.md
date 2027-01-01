# progress.md — categories finished in all 18 languages

Each line: the category, its folder count, the date it was verified, and notes. Closed items keep their IDs.

- `10_SortingAndSearching`: 44 folders, verified 2026-12-08 (the pilot, D7). All 18 languages pass in every folder.
- `40_NetworkingAndWeb`: 3 folders, verified 2026-12-08, re-verified from this repository 2026-12-09.
  - URL-parser: the 14 RC test URLs, split by RFC 3986; user files keep their URL libraries.
  - _WebScraping: timeanddate.com UTC page, saved copy `utc_page.html`; WASM and Vala read only the saved page.
  - YahooSearchInterface: parses only the sample pages `yahoo_results_p1.html` and `_p2.html` (D8).
  - Written from the task description (D9), except main_c (_WebScraping) and main_py (Yahoo) from old RC copies.
- `07_SoftwareLicensing`: 1 folder, verified 2026-12-09 (W1). All 18 languages pass.
  - TextProcessing_MaxLicensesInUse: the RC log `mlijobs.txt` (99 licences at two times). RC code for c, cpp, go,
    kt, java and jl; the other eight transliterate
    main_py. main_rs fix: `cwd.join("/rsc/...")` opened the drive root; now `rsc/...`. The data is in the folder
    twice (`mlijobs.txt` for RC code, `rsc/mlijobs.txt` for the user files); the copies are identical.
- `05_CodeQualityAndVerification`: 2 folders, verified 2026-12-09 (W2), under D13 and D14.
  - TestAFunction: all 18 pass. Shared data: main_py's 9 cases plus the 2^15 long strings; prints
    "All tests passed!". RC code (test frameworks removed) for c, cpp, go, kt, java, swift, cs, jl; the other
    six transliterate main_py. Dart, Kotlin and Java use always-on checks (their assert is off by default).
  - Assertions: all 18 pass (C after the move to zig cc, 2026-12-09); prints "Assertion passed: the value is 42". User files: the failing `x == 5` assert
    became a comment and a print line was added (D13). main_c was first blocked from running by the endpoint
    protection agent. The old `Assertions_c.c` was removed on the owner's word.
- `04_ReportComponents`: 5 folders, verified 2026-12-09 (W3, sub-agents, re-verified by the main session).
  - CSV-ToHTML-Translation: main_py's extra-credit output (THEAD/TBODY, escaped text). User files fixed to the RC
    behaviour (D5): main_py had 3 of the 5 CSV rows and an XML declaration; main_rs used HashMap (random attribute
    order), 4-space indent and TD headers; main_ts TD headers and an XML declaration.
  - CreateAnHTML-Table: a fixed 5x3 table replaces the random numbers in every language, user files included
    (main_rs lost its `rand` dependency).
  - StemAndLeafPlot: main_py's plot and key. main_rs (RC Rust) and main_ts replaced D17 placeholders.
  - VisualizeATree: main_py's pprint layout of three nested tuples. main_rs and main_ts replaced D17 placeholders.
  - _PlotCoordinatePairs (D16): every language writes the same `plot.svg` (committed) of the task's 10 points. The
    user's GUI programs (toga, wry, Deno webview; a different curve) now write the SVG. `rsc/index.html` (the shared page the GUI versions displayed) was deleted as unused.
- `33_ConcurrencyAndPerformance`: 5 folders, verified 2026-12-09 (W4, sub-agents, re-verified by the main session).
  Timings go to stderr (D18). The `SpeedTest` archive folder (no `main_` files) is untouched.
  - SynchronousConcurrency: a new `input.txt` (5 lines); prints them and "Printed 5 lines.". main_rs and main_ts
    replaced D17 placeholders. RC Kotlin deadlocked (join before take): the two lines swapped. WASM is sequential.
  - TimeAFunction: `<call> -> <result>` lines on stdout. main_py gained a `report` helper; `pow(2, 100)` became
    `pow(2, 30)` (2^100 does not fit 64 bits and prints differently as a float).
  - _ParallelCalculations: 115797840077099 = 544651 x 212609249. User files unchanged apart from headers.
  - _SpeedTest/Looping and _SpeedTest/_Calc_N (D19, the owner's own benchmarks): Looping prints a two-line summary of
    the 1,000,000-number string; Calc_N prints `n = N, ans = A`. Calc_N has a 300 s timeout and Nu exempt (D20);
    its stale compiled `main_ts.js` was deleted on the owner's word.
- `15_CombinatoricsAndPuzzles`: 10 folders, verified 2026-12-09 (W5, sub-agents, re-verified by the main session).
  - DijkstrasMultiple-DwellingProblem held Dijkstra's algorithm, not Dinesman: split (D21) into
    `DinesmansMultiple-DwellingProblem` (all 18 new, from RC Python) and `08_DataStructures/DijkstrasAlgorithm` (for W9).
  - User files changed for output only: CartesianProduct rs/ts list printing; CombinationsAndPermutations rs/ts
    print "12.0" and exact big values (ts BigInt); IntersectingNumberWheels py/ts trim the echoed group; OrderedPartitions
    and WaterCollected ts array printing; PowerSet ts spacing and rs label `powersetlist(`; SuperpermutationMinimisation
    py/rs/ts timings and the runtime ranking to stderr (D18), rs/ts names and padding as py.
  - RC fixes: Java OrderedPartitions skipped the first permutation; C/Go sorted to the task order.
  - SuperpermutationMinimisation: RC solutions use a different single algorithm, so all 15 new files transliterate
    main_py's five-algorithm comparison. Nu takes about 6.5 min: 480 s timeout (D22).
- `12_TextProcessingAndWordGames`: 13 folders, verified 2026-12-09 (W6, sub-agents, re-verified by the main session).
  - Data paths use forward slashes (`rsc/...`) so Swift and Vala in WSL read the same path; no program prints a
    machine path (TextProcessing_2 printed one: now `rsc/readings.txt`).
  - Anagrams_DerangedAnagrams had no main_ files: all 18 new; `unixdict.txt` copied in from Anagrams.
  - Interactive tasks use a fixed script of moves: Textonyms (269, paw, home, 12, 9999999999, empty line), Wordiff
    (players alice and bob, start word boat, a rejected last move). WordSearch uses a shared 32-bit LCG, seed 12345.
  - User files with real changes: hash order made fixed (Anagrams rs, TextProcessing_2 rs, WordLadder rs, WordFrequency
    rs), Python-style list printing (several rs/ts), WordFrequency n fixed at 10 (no prompt) and ts Unicode words,
    Textonyms and Wordiff rs/ts printing (and Wordiff game rules) rewritten to match main_py and the RC task,
    WordSearch py/rs/ts use the LCG (rs lost `rand`, ts its network import), WordleComparison py writes UTF-8.
  - RC fixes: WordLadder searched a list it was shrinking; WordleComparison C/Java could turn green into yellow.
  - WordSearch Nu takes about 75 s (limit 90 s). TextProcessing_1 Zig uses the standard File.Writer (a Windows-only
    WriteFile workaround from a sub-agent was removed; large pipe output works).
  - Deleted on the owner's word: unused data copies (Anagrams, IsogramsAndHeterograms and WordSearch `unixdict.txt`,
    TextProcessing_1/2 `readings.txt`, Wordiff `rsc/unixdict.txt`) and TextProcessing_1 `V0.txt` (old C output).
- `21_HashingChecksumsAndValidation`: 9 folders, verified 2026-12-09 (W7, sub-agents, re-verified by the main session).
  - SHA-1's user files were an XOR "vault": moved to `20_Cryptography/SHA1Vault` (D24); SHA-1 written fresh, data
    from RC Python ("Ars longa, vita brevis").
  - SHA-256-MerkleTree reads the task's `title.png` (D23); user files default to it with 1024-byte blocks.
  - miniMiner (owner's demo, D23): nonce 3803385; rs/ts data aligned to main_py (6 zeros, 13,000,000); ts prints
    deterministically after all workers reply; `worker.ts` kept; 240 s timeout for V (D25).
  - Hashes by hand where no standard library has them (C, C++, Dart, Swift, WASM; some single-block only).
  - User files: ParallelBruteForce py/rs/ts print in the task's hash order; MD5, ISIN, UPC, SHA-256, Verhoeff mostly
    headers or print format only.
  - RC fixes: ISIN V reported valid ISINs invalid, Dart read past short input; UPC C dropped the last digit.
- 2026-12-09, R1 04_ReportComponents (5 folders, 25/25 each): D from RC in 4 folders, F# from RC in 2; C3, Odin
  and Grain transliterated (RC has none). Grain writes plot.svg through WASI calls
  (`wasi/file`). `rcfetch.ts` now finds the five new languages' sections.
- 2026-12-09, R1 05_CodeQualityAndVerification (2 folders, 25/25 each): C3 (Assertions), Odin (TestAFunction) and D
  (both) from RC; D's RC unittest needs -unittest, so its asserts also run from main; Odin's core:testing became plain
  asserts (verify runs odin build). The rest transliterated.
- 2026-12-09, R1 07_SoftwareLicensing (1 folder, 25/25): D adapted from RC; the rest transliterated. Grain
  reads mlijobs.txt through WASI calls. C# failed after a dotnet-sdk-lts update until D28.
- 2026-12-09, R1 10_SortingAndSearching, part 1 (32 of 44 folders, 25/25 each, committed): D from RC where
  in most folders, F# from RC in about 10, C3 (BinarySearch) and Odin (SearchAList) from RC; the rest transliterated.
  JRMHybridSort had no expected_output.txt and printed only timings: converted under D29 (all 24 files; owner files
  py/rs/ts: minstd data, timings to stderr, sorted/agree checks; rs dropped the rand crate and its descending data now
  runs size..1). Nu now runs all four sizes (about 55 s).
- 2026-12-11, R1 10_SortingAndSearching, part 2 (folders 33-44, 25/25 each; the category gate passed 44/44): D from RC where
  RC has one, F# from RC in QuickSort and SelectionSort. SleepSort: Grain sleeps in
  one timer loop (WASI has no threads). C# and F# moved to .NET 10 mid-batch (D30); every main_cs passed unchanged.
- 2026-12-11, R1 12_TextProcessingAndWordGames (13 folders, 25/25 each; the category gate passed 13/13): D from RC in 9
  folders (not WordLadder, WordWheel, Wordiff, WordleComparison), F# from RC in Anagrams, TextProcessing_2 and
  WordFrequency; the rest transliterated. TextProcessing_1 D parses with C strtod (to!double misrounded 3 values).
  IsogramsAndHeterograms Grain pre-filters long level-1 words (stack depth); WordSearch Grain filters to a-z instead of
  lowercasing (the dictionary is lowercase). Grain runs take up to about 41 s.
- 2026-12-11, R1 15_CombinatoricsAndPuzzles (10 folders, 25/25 each; the category gate passed 10/10): D from RC in 9
  folders (SuperpermutationMinimisation's RC D is greedy-only, so it is transliterated), F# from RC in
  CartesianProduct and PowerSet; the rest transliterated. CombinationsAndPermutations C3/Odin use f64 like main_c
  (C(60,30) is exact). SuperpermutationMinimisation Grain stores permutations as base-8 codes and tracks window
  codes instead of substring search (a string port took over 120 s; now about 42 s; same algorithms and output).
- 2026-12-11, R1 21_HashingChecksumsAndValidation (9 folders, 25/25 each; the category gate passed 9/9): D from RC in
  6 folders, no F# from RC; the rest transliterated (miniMiner keeps its own line-1 header, D23). Hashes come from the
  standard library in C3, Odin, D and F#; Grain hashes by hand. ParallelBruteForce and miniMiner:
  Grain is single-threaded; Grain hashes with runtime/unsafe WasmI32 and Memory (boxed Uint32 was
  about 50 times slower in one, out of memory in the other); Grain now 3 s and 9 s. C3 is 0.8.7 now.
- 2026-12-12, R1 33_ConcurrencyAndPerformance (5 folders, 25/25 each, Calc_N Nu exempt; the category gate passed 5/5):
  D from RC in SynchronousConcurrency, TimeAFunction and _ParallelCalculations, F# from RC in TimeAFunction; the rest
  transliterated. Looping and Calc_N keep the owner-benchmark line 1, line 2 "Transliterated from main_x." only.
  C3, Odin, D and F# use threads where the folder does; Grain runs single-threaded (header says so).
  Grain uses runtime/unsafe WasmI32/WasmI64 in Looping, _ParallelCalculations and Calc_N. Calc_N alone: Grain 110 s (300 s limit).
- 2026-12-14, R1 40_NetworkingAndWeb (3 folders, 25/25 each; the category gate passed 3/3), which finishes R1: all 92
  folders hold 25 languages. D from RC in YahooSearchInterface and _WebScraping; the rest transliterated. Yahoo: all
  six parse the saved pages only. _WebScraping: C3, Odin, D and F# fetch live (curl or HttpClient) with the saved-page
  fallback; Grain always reads the saved page (no network in WASI) and exit 1 with a stderr note
  when the time is missing.
- 2026-12-14, W8 22_EncodingAndCompression (13 folders, 25/25 each; the category gate passed 13/13): one sub-agent
  per folder, all 22 non-user languages written at once. RC solutions used where they exist (many fixed: buffer
  overruns in C, Zig overlapping copy, Julia sort keys, Swift/D/Zig API drift); the rest transliterated.
  - Owner decisions: MorseCode writes morse.wav (D32; 1.34 MB; rsc/ removed as unused); URL decoding and encoding
    test the task's cases (D33); Base64 encode data reads the Internet Archive favicon.ico (D34).
  - User files changed (each reported exactly by its agent): output format (LZW rs/ts, MoveToFront rs/ts, BWT rs,
    UTF-8 rs/ts, Soundex py true/false); real bugs (Huffman ts tie-break, VLQ rs/ts bit order, Greek tables in py/rs/ts
    mapped to Latin letters, URL-Encoding ts double-encoded UTF-8); Huffman rs was a D17 placeholder (replaced).
  - scripts/cleanup.ts: a file name now matches only as a whole word ("_c.c" inside "main_c.c" no longer counts), and
    header lines (ending "See ATTRIBUTION.md.") no longer keep an old RC copy alive.
- 2026-12-14, W9 08_DataStructures (20 folders, 25/25 each; the category gate passed 20/20): one sub-agent per folder.
  Lists in the linked-list folders print as values joined by " -> ".
  - Owner decisions: Dijkstra's graph is directed as the task says (py/rs/ts had reverse edges; now a->c->d->e);
    K-d-Tree py/ts use a fixed minstd generator, 1000 points, no timing, 6 decimals (D18); thin demonstrations
    are left for a later pass (E1 in open-work.md).
  - User files changed: CompoundDataType rs/ts format; AssociativeArray_Iteration rs/ts keys loop;
    RemoveDuplicateElements rs/ts single quotes; Stack py to Python 3 plus a demo; Ukkonen ts bug fixes (it crashed)
    and py written new (it was empty). D17 placeholders replaced: rs in Stack, TreeTraversal, TreeDataStructures,
    TreeFromNestingLevels, K-d-Tree and Ukkonen; ts in Stack, TreeTraversal, TreeDataStructures, TreeFromNestingLevels.
  - Ukkonen adds piDigits.txt (100,000 decimals; results match RC Go and Java). Nu keeps its tree in in-memory SQLite
    (stor), because list updates copy the whole list.
- 2026-12-14, W10 20_Cryptography (13 folders, 25/25 each; the category gate passed 13/13): one sub-agent per folder;
  cipher outputs show a round trip, and random keys became fixed values (task examples or minstd).
  - Owner decisions: RSA code rewritten to the task on its key, no library (D35); One-time pad is a fixed demo on the
    task's pad, saved as pad.1tp (D36); Caesar keeps case and spaces; BaconCipher's bacon_cipher.mod (gfortran
    output) removed; three thin outputs added to E1.
  - User files changed: Chaocipher py/rs/ts permu reversed the prefix (fixed) and gained a decryption line; Bifid rs
    stray commas; Bacon ts stray space; PlayFair py/rs/ts fixed inputs instead of terminal prompts; Substitution
    py/rs/ts fixed minstd key (rs lost its rand crate). HellmanKeyExchange, SHA1Vault, TranspositionCipher are
    original examples (headers only).
  - Big integers: C, C++, Swift, Vala, Nu, WASM and Grain use hand-written limbs for RSA; C3's
    bigint mod_pow crashes and Grain's % fails past 64 bits (toolchains.md).
- 2026-12-15, W11 32_OSSystemAndInterop (9 folders, 25/25 each with the approved exemptions; the category gate passed
  9/9): one sub-agent per folder.
  - Owner decisions: D37 (C host for Use another language), D38-D40 (exemptions for FFI, event log, machine code),
    D41 (early exit 0), D42 (ExecutableLibrary in one file), D43 (system time on stderr), D44 (Unix_ls lists the
    folder), D45 (verify prebuild and host options; cleanup keeps prebuild sources), D46 (WSL interop on).
  - User files changed: CallFunction py/ts load the library from EXAMPLE_BUILD_DIR (py gained the missing sys import;
    ts moved from deno.land/x/plug, which printed to stdout, to Deno.dlopen); ExecutableLibrary py prints the library
    demo; MachineCode py uses x64 bytes, a 64-bit VirtualAlloc result and VirtualFree; ProgramTermination py defines
    `problem` and exits 0 after an atexit cleanup; SystemTime py prints the time on stderr; Unix_ls py headers only;
    UseAnotherLanguage py/ts were empty (written new). D17 placeholders replaced: rs in all eight user folders, ts in
    ExecutableLibrary, MachineCode, ProgramTermination, SystemTime, Unix_ls.
  - Extra files kept: fakeimglib.c and host.c (prebuild sources), hailstone_lib.py (imported by main_py).
    CallFunction has a main_tinygo.go (TinyGo has no syscall.LoadDLL). Nu reads stdin with findstr in
    UseAnotherLanguage (its `input` hangs on a pipe). WriteToWindowsEventLog writes real Application-log entries
    (source WriteToWindowsEventLog, ID 1000) on every verify run.
- 2026-12-15, W12 02_StringsAndText (24 folders, 25/25 each; the category gate passed 24/24, then D50's extension
  passed its folder's full verify): two waves of 12 sub-agents, one per folder.
  - Owner decisions: D47 (StringComparison drops Python type/identity lines), D48 (StringLength: bytes and code
    points of three strings), D49 (StringAppend's main_notypes_ts.ts deleted), D50 (StripControlCodes prints both
    results), D51 (StripBlockComments keeps the nested sample; nine languages ported from main_py), D52
    (SearchAParagraphsText's top-level Traceback.txt deleted).
  - User files changed: SearchAParagraphs py/rs/ts forward-slash path; Sorensen py PEP 723 multiset, UTF-8 read and
    stdout; StripWhitespace py prints repr(); StringComparison py/rs/ts (D47, and 5.0 became 5); StringLength py/rs/ts
    (D48); formatting-only fixes so rs/ts match py: StringCase title quirk, MultiSplit quotes, StringMatching
    True/False, WordWrap rs first-fit and ts word-wrap options; StripControlCodes py/rs/ts print both results (D50;
    D's RC loop iterated bytes, now dchar). Every other user file got header lines only.
  - Hand-written matchers where no regex library is available (C, Zig, C3, WASM, Grain in
    RegularExpressions). Header fixes made in review: StringInterpolation cpp back to the RC code, StringLength dart
    and c, UnicodeStrings (nine "Based on" lines became "Adapted from"), TokenizeAStringWithEscaping c.
  - Seen once each, passed on rerun: Vala left a main_vala.vala.c in the folder; C3 failed with no change.
- 2026-12-15, W13 31_InterpretersParsersAndVMs (10 folders, 25/25 each; the gate passed 10/10, then D56's trace
  passed its folder's full verify; Compiler moved to W13b, D53): one sub-agent per folder.
  - Owner decisions: D53 (Compiler is W13b), D54 (REPL folder defines and calls f), D55 (small evaluators where no
    eval), D56 (RPN to infix prints the stack trace), D57 (ArithmeticEvaluation to E1), D58 (.vb placeholder deleted).
  - User files changed: RuntimeEvaluation ts uses eval (D55), py comment 35; Subleq py/rs/ts read subleqCode.txt;
    RPN-ToInfix py VERBOSE=True (D56). Every other user file got header lines only.
  - Python float repr matched everywhere in RPN-Calculator (exact binary fractions; D, Vala, C3, WASM print 13
    decimals and trim). Fixed RC bugs, noted in headers: C precedence in RPN-ToInfix.
    REPL headers for Swift, V, TS, Julia, Nu, F# are illustrative.
- 2026-12-15, W13b 31_.../Compiler (eight stage folders, 25/25 each; the gate passed 8/8): one sub-agent per stage.
  - Restructure (D53, D59): per-stage ATTRIBUTION.md, eight root ATTRIBUTION.md rows, main_C.C renamed main_c.c,
    each stage reads argv[1] or input.txt (the task page's example; stage 05 uses the RC C tests, stage 06 the RC
    Julia AST). The shared .t files stay in Compiler/. Owner decisions: D60 (stage 05 drops five RC solutions), D61
    (stage 01 main_c skeleton completed), D62 (stage 02 made-up example).
  - User files with real fixes, all named in Changed lines: 02 c (buffer and growth bugs); 04 c (stray space), ts
    (missing method, string split); 05 py/ts (caret column); 06 py (stdin read, C division), ts (never ran); 03 ts
    (multi-line comments), py (escaped strings); 07 c (address width), ts (reader, value split); 08 c (stack size,
    MOD), ts (reader). Every rs was a D17 placeholder and is replaced.
  - RC bugs fixed and noted in headers: Rust jump offsets (07), Julia If and ops table (07), Rust AST reading
    (06), C++ uninitialized op_code (08). Java/Kotlin column-15 splits now split at
    whitespace. Lexer RC limits left under R1: backslash escapes in py/ts/cs/jl, '@' in jl, D on the Mandelbrot test.
- 2026-12-15/16, W14 06_UserInterface (24 folders; the gate passed 24/24, the five GUI folders one at a time, with
  the D69 exemptions): two waves of 12 sub-agents.
  - Owner decisions: D63 (Q3: skip what a language cannot do), D64 (verify args/stdin), D65 (ANSI codes, no curses
    or waits), D66 (MusicalScale WAV, shared 3D art), D67 (self-closing GUI windows), D68 (toga via uv), D69 (GUI
    exemptions: Nu, WASM, Grain; Swift and Vala in WindowManagement), D70 (replaced RC code kept), D71
    (MusicalScale rsc/ deleted).
  - Script changes: verify args/stdin (D64), pyUv (D68), WebView2Loader.dll copied next to the Rust exe; status.ts
    counts a D63 exemption as present.
  - Owner files changed (Changed lines): most terminal-control main_py (D65), Menu_text and UserInput_text ts (Deno
    prompt() returns null on a pipe), ColouredText py (colorama strips codes on a pipe), MusicalScale py/rs/ts (D66),
    3D ASCII py/rs/ts (no network), the four toga apps py/ts/rs (D67 self-close and check lines).
  - Fixed in review: four headers that misstated the RC source; Go LockOSThread in WindowManagement and
    Menu_Graphical; WindowCreation rs timer started before the loop (hung when the webview was slow).
  - Untested branches: real-console reads (Dimensions, ten PositionalRead languages) run only the fallback under verify.
- 2026-12-16, W15 30_ProgrammingLanguageComponents (35 folders; the gate passed 35/35): three waves of sub-agents.
  - Owner decisions: D72 (per-language expected output, ten folders), D73 (emulate a missing feature, say so), D74
    (library-dependent floats: 14 significant digits, ties to even), D75 (TruthTable keeps its input loop; stdin.txt),
    D76 (PointersAndReferences py additions kept; VariableSize_Set ts measures; UndefinedValuesvb.vb deleted).
    CallObjectMethod/my_class_module.mod (unreferenced gzip) deleted. D68 moved from uv to `pixi run --script`.
  - Script changes: verify `perLang` (D72) and `pyScript` (renamed from pyUv); TruthTable stdin entry.
  - Owner files changed (Changed lines): CallFunction py/ts round(2.6); FunctionComposition py/ts (D74);
    PointersAndReferences py; Polymorphism py (no id address); PragmaticDirectives py (undefined `problem`);
    Reflection_ListProperties ts (reflection); Reflection_ListMethods rs (`#[unsafe(no_mangle)]`); StackTraces py
    (trace to stdout); TruthTable py/rs/ts (D75); VariableSize_Get py (Python 3 array codes); VariableSize_Set ts
    (D76); Variables py (prints); VariadicFunction py (a variadic function); AnonymousRecursion rs/ts.
    All 21 main_rs and 16 main_ts D17 placeholders in 30 replaced.
  - Watch: VariableSize_Get py uses array 'u', removed in Python 3.16 (a DeprecationWarning on stderr now).
- 2026-12-16, M1 trial (04, 05, 07, 40: 11 folders, 24/24 each): one sub-agent per folder added main_mojo.mojo, all
  transliterated from main_py (RC has no Mojo solutions there). Hand-written parsing where Mojo has no library: CSV
  and HTML (CSV-ToHTML), URL splitting (URL-parser), page scraping with `find` (YahooSearch, WebScraping; both read
  the saved page). Six files had a third header line above the conda-script block; moved below it.
- 2026-12-17, M1 08_DataStructures (20 folders, 24/24 each): two waves of sub-agents; all transliterated (rcfetch:
  no 08 task has a Mojo section). Linked lists and trees use parallel lists linked by index inside a struct.
  Lessons added to agent-brief.md (assignment to x[i] from a call that appends to x loses the write).
- 2026-12-17, M1 02_StringsAndText (24 folders, 24/24 each): two waves; all transliterated (no RC Mojo sections).
  Review replaced needless workarounds with the stdlib: String.format (StringInterpolation), upper()/lower()
  (StringCase), startswith(prefix, start) (MultiSplit), repr() (StringComparison, MultiSplit,
  TokenizeAStringWithEscaping). Real gaps kept and noted in headers: no regex (RegularExpressions uses
  endswith/replace), no textwrap (WordWrap), no fixed-decimal float format (Sorensen-Dice), no swapcase/title.
- 2026-12-17, M1 12_TextProcessingAndWordGames (13) and 15_CombinatoricsAndPuzzles (10), 24/24 each: all
  transliterated (no RC Mojo sections). Review replaced needless helpers with the stdlib: join (Textonyms),
  lower() (LetterFrequency), sort(xs, cmp_fn=f) (IsogramsAndHeterograms), String(list) for Int lists
  (WaterCollectedBetweenTowers, CartesianProduct, PowerSet). SuperpermutationMinimisation now prints its
  timings to stderr like the Python (D18). WordSearch nu timed out once under parallel load; passes alone.
- 2026-12-17, M1 10_SortingAndSearching (43 of 44 folders, 24/24 each): three waves; all transliterated (no RC
  Mojo sections). Sort algorithms written by hand; the builtin sort only where main_py calls sorted()/sort(),
  with `sort[stable=True]` where Python's stability matters. Review fixes: RankingMethods prints Float64 ranks
  (no doubled-int trick); SearchAListOfRecords drops a duplicate field; BogoSort uses std.random shuffle;
  JRMHybridSort keeps its stable/quicksort branch; 20 hand-written join helpers replaced by `" ".join(list)`.
  SleepSort has no Mojo: Mojo 1.2 has no public threads or tasks; waits on the owner's choice.
- 2026-12-17, M1 10 SleepSort (24/24): Mojo 1.2 has no public threads or tasks; owner chose one timer loop that
  sleeps until each wake-up time, as the Grain version does. The pattern is in agent-brief.md for 33.
- 2026-12-17, M1 20_Cryptography (13 folders, 24/24 each): one wave; all transliterated (no RC Mojo sections).
  Hand-written where Mojo 1.2 has no library: SHA-1 (SHA1Vault), string.printable (SubstitutionCipher), modular
  pow (HellmanKeyExchange). Review fixes: RSA-Encryption uses UInt256 with a shift-and-add mul_mod instead of a
  hand-made limb big integer; _One-timePad uses rstrip(); line 2 of the three non-RC folders (no ATTRIBUTION.md)
  now reads "Transliterated from main_py.py." like the other languages there.
- 2026-12-17, M1 21_HashingChecksumsAndValidation (9 folders, 24/24 each): one wave; all transliterated (no RC
  Mojo sections). MD5, SHA-1 and SHA-256 are hand-written (no hashlib); ParallelBruteForce runs on one thread
  like Grain (no public threads). Review: ValidateISIN uses atol(c, 36) and print(List[Bool]) instead of a
  hand-made base-36 expansion and output string; UPC's slice-clipping and reverse helpers kept (real gaps).
- 2026-12-17, M1 22_EncodingAndCompression (13 folders, 24/24 each): one wave; all transliterated (no RC Mojo
  sections). std.base64 for both Base64 folders; hand-written URL encode/decode, regex-free Greek
  transliteration, a scanned heap for HuffmanCoding (no heapq); MorseCode writes the same morse.wav bytes.
  Review: MorseCode and Soundex use a Dict like the Python (agents had written if-chains); bin()/hex() replace
  hand-made formatters (VariableLengthQuantity, UTF-8_EncodeAndDecode); Burrows-Wheeler uses plain sort().
- 2026-12-17, M1 30_ProgrammingLanguageComponents (35 folders, 24/24 each; 10 perLang expected_output.mojo.txt):
  three waves; all transliterated (no RC Mojo sections; Metaprogramming rcfetch checked by me). Real Mojo
  features where they exist (reflection, comptime, Pointer, __getattr__, list comprehensions, backtick
  identifiers); D73 header notes where Mojo 1.2 lacks one (no inheritance, eval, stored closures, runtime
  traceback, method reflection). Review fixes: NamingConventions follows the official stdlib style guide
  (comptime values are snake_case; the agent had claimed UPPER_SNAKE_CASE); VariableSize_Set uses std.complex
  (the agent had claimed Mojo has none); RespondToUnknownMethodCall takes `*args: String` so the call reads
  `ding("dong")`; FunctionComposition's D74 tie cases run and pass; ScopeModifiers header rewritten.
- 2026-12-17, M1 31_InterpretersParsersAndVMs (18 folders incl. the 8 Compiler stages, 24/24 each): two waves,
  all transliterated (no RC Mojo sections). Review fixes: ArithmeticEvaluation and RuntimeEvaluation_InAnEnvironment
  power loops became `**` (the loop was wrong for negative exponents); byte-copy loops became stdlib calls
  (both RuntimeEvaluation folders); Shunting-yard ops back to a Dict (was three if-chain functions);
  Compiler_08 opcodes renamed snake_case (`op_fetch`); Compiler_01 sent back twice to add `--debug`, the
  mismatch diagnostic and the output file (stdout and written file checked against main_py.py); UTM and
  Subleq use list comprehensions and `chr()`. D73 gaps kept: no regex (hand scanners), no eval, no struct.pack.
- 2026-12-17, M1 32_OSSystemAndInterop (9 folders, 24/24 each; wasm/grain/nu exemptions unchanged): one wave, all
  transliterated. Native Mojo for the hard ones: CallFunctionFromSharedLibrary via OwnedDLHandle (the real .so,
  handle 100), MachineCode via mmap and a bitcast function pointer, WriteToWindowsEventLog via std.subprocess and
  powershell.exe (as Swift/Vala), UseAnotherLanguageToCallAFunction under host.exe unchanged. Unix_ls
  expected_output.txt gains `main_mojo.mojo`. Review fixes: SystemTime uses Python `time` (D79, first use) instead
  of hand calendar math; ExecutableLibrary slices, sep="" and a Dict Counter; MemoryAllocation moved off the
  deprecated alloc to alloc(Layout)/dealloc. Two agents left background jobs (a WSL `find /`, a hung `cat`); both
  were stopped and the brief now forbids them.
- 2026-12-18, M1 33_ConcurrencyAndPerformance (5 folders, 24/24; _Calc_N nu exemption unchanged): owner decision
  D80 (native threads, not Python async). _ParallelCalculations runs one pthread per number; _Calc_N splits a1
  across num_logical_cores() pthreads (about 17 s with compile, limit 300 s); SynchronousConcurrency is a state
  struct (the Python generator); Looping and TimeAFunction time with perf_counter_ns to stderr. Review fix:
  TimeAFunction qsort uses list comprehensions as the Python. Lesson: `keep()` stops dead-call removal in timing loops.
- 2026-12-18, M1 06_UserInterface (24 folders): Console and TerminalControl folders transliterated from Python;
  TakeNotesOnTheCommandLine uses Python datetime (D79). GUI folders follow D81: _WindowCreation and OpenGL use
  libX11 (+libGL), _Menu_Graphical, _UserInput_Graphical and WindowManagement use GTK. MusicalScale's WAV is
  byte-identical to Python's (352844 bytes). verify.ts passes `--` before Mojo arguments (Command-LineArguments).
  WindowManagement Mojo is exempt like Swift and Vala (D69, WSLg ignores minimize/move/unmaximize; owner kept the
  file). Review fixes: SparklineInUnicode parses with a comprehension, PositionalRead slices by byte; Command-LineArguments
  is an argv loop written in review.
- 2026-12-18, H49 (workspace letter; owner chose GFDL examples + MIT scripts, removing macOS junk, PROVENANCE.md beside
  data, replacing Lenna at W17): `LICENSE` is the GFDL 1.3 text from gnu.org; `scripts/LICENSE` the MIT text (Jon
  Marcum) and an SPDX line in every script. THIRD-PARTY-NOTICES.md: Julia Microbenchmarks (MIT, an older snapshot of
  JuliaLang/Microbenchmarks; randmtzig.c's BSD notice kept), the Benchmarks Game pidigits programs (BSD-3, text from
  its licence page), Moment_c.zig (zig translate-c output). 22 PROVENANCE.md files; unixdict.txt and dwyl words.txt
  checked byte for byte against their sources (only the final newline differs). New `scripts/headers.ts`: it found 14
  real defects (10 headers in 10 lacking "See ATTRIBUTION.md.", 4 MemoryAllocation files with an empty line 1), fixed.
  19 .DS_Store/._ files removed and ignored. No compiled binaries are committed.
  Owner, same day: the Project Gutenberg START/END lines were removed from WordFrequency's les_mis_135-0.txt
  (Gutenberg's terms: its licence, or no Gutenberg references); expected counts of "the" and "of" fall by 2.
- 2026-12-18, W16 03_FilesAndDataFormats (25 folders, 24/24; owner chose D82 work folders, a committed Walk fixture,
  Create a file skipping the root, and deleting old outputs after review): one agent per folder in three waves. Writing
  programs work in `work_<key>/` (gitignored) and remove it with a 50 x 20 ms retry helper after Windows' delete-pending
  state failed rmtree and Dart's existsSync; four TruncateAFile helpers that called themselves were rewritten to raise
  after the loop. The D17 placeholders of 03 are replaced. Owner answers (D83): SimpleDatabase runs with `-i` and
  stdin.txt (exceptions entry), the UTF-8 input is `RosettaGrüße€`, `_SecureTemporaryFile` uses the OS temp folder.
  20 old outputs, copies and a VB template deleted; 4 PROVENANCE.md files (CSV, config, XPath, rosetta.conf).
- 2026-12-31, W17 01_Mathematics (101 folders, 24/24, on the Mac): one agent per folder, each folder verified again before its
  commit. Random input comes from minstd (D29), images are PPM (D84), printed digits are cut to those every language agrees on
  (D74). The two AccuracyTests folders show each language's own output instead (D89, RESULTS.md). Old copies, empty files and
  Ackermann templates were deleted after they were read. New: KNOWN-ISSUES.md (D87), outputs per system in verify (D89).
- 2026-12-31, speed test merge (D93, on the Mac): `_SpeedTest` merged into `SpeedTest`, 11 old copies deleted after they were
  read. Six topics became examples (24/24 each, TypeScript also in Node). The owner's interpolation search divided 0 by 0 when
  the range shrank to equal ends; fixed, with a `[4]` test case, and 60,000 random lists then gave no wrong result.
  Then 19 more old files that newer programs cover were deleted after they were read: binary and linear search, insertion sort,
  quicksort, nine Runge-Kutta files, the beam moment leftovers (with Moment_c.zig) and pidigits.ts.
- 2026-12-31, D94: move-in merged to main and deleted; Microbenchmarks moved to `Benchmarks/`. SpeedTest/NarcissisticNumbers, 24/24 on
  the Mac (TypeScript also in Node), written by three agents, verified and timed again alone (RESULTS.md).
- 2027-01-01, SpeedTest/Runge-Kutta (D94), 24/24 on the Mac (TypeScript also in Node), timed alone (RESULTS.md); V, Vala and C# speed
  tests are built with optimization (D95) and Looping, Calc_N and NarcissisticNumbers passed again in those three languages.
- 2027-01-01, SpeedTest/GaussianElimination (D94), 24/24 on the Mac (TypeScript also in Node), timed alone (RESULTS.md). NumPy in its
  Python program and in Runge-Kutta's (D96); faer, nalgebra and Math.NET measured and not used.
- 2027-01-01, SpeedTest/PiDigits (D94), 24/24 on the Mac (TypeScript also in Node), timed alone (RESULTS.md). GMP through verify's new
  `systemLibrary` (D98); the big numbers written out in WebAssembly, Grain and Nu matched GMP at ten other lengths. V's times in
  Runge-Kutta and GaussianElimination were measured again with 0.5.3, since helper scripts had picked up 0.5.2.
- 2027-01-01, four old speed test folders deleted (owner), since newer programs cover them: SpeedTest_GaussianElimination, _RungeKutta,
  _Looping and _pidigits (with the Benchmarks Game notice). `SpeedTest_NarcissiticNumbers` stays (D93).
- 2027-01-01, SpeedTest/NarcissisticNumbers finds all 89 numbers (owner), with a search up to 60 digits that proves there are no more;
  24/24 on the Mac (TypeScript also in Node), the same numbers as OEIS A005188. Then the owner's old folder was deleted; its six Python
  and JavaScript files are in `reference/`.
