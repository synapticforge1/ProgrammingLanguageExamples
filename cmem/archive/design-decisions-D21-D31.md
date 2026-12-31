# design-decisions D21-D31 (archived)

Moved from design-decisions.md on 2026-12-31 to keep that file under its size limit; newest last.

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
- **D26 (2026-12-09): 24 languages.** The owner added C3, Odin, D (LDC), F# script and Grain
  (keys c3, odin, d, fsx, grain; `LANG_FILES` in `scripts/lib/paths.ts`). The owner chose to add the five
  to the 92 finished folders first (R1), category by category, before W8; until then status counts 0 complete.
  New-language files follow the same rules (R1-R7, headers); Grain runs as WASI under wasmtime.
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
