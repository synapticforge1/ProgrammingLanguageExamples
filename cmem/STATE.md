# STATE: ProgrammingLanguageExamples

Updated: 2026-12-18, after M1 33 (`33_ConcurrencyAndPerformance`, 5 folders); next is M1 06

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 24 languages (D78; TinyGo, D27, reuses main_go.go).
- 374 example folders in 19 categories (367 until the Compiler split, D53/D59). 248 passed in the 23 other
  languages by W15 (2026-12-16); with Mojo (M1) 224 pass in all 24 and are committed. 06 (24) still lacks Mojo;
  03 (25) and 01 (101) are W16 and W17.
- 2026-12-09: moved here from the old examples folder (D11), which is now deleted; scripts in `scripts/`,
  memory in `cmem/`. The working tree is LF. The gate passed on all 47 complete folders.
- `scripts/verify.ts` builds C# before running it, and runs C, C++ and Zig with `zig run` (D15). Owner-approved
  per-folder exceptions (timeout, exempt languages, prebuild steps, a host) are in `scripts/lib/exceptions.ts`
  (D20, D45). WSL interop is on (D46).

## Review
- Run for: none in progress
- Position: not applicable
- Open issues: 0
- Platforms passed: not applicable

## Next
1. M1 (owner, 2026-12-16): Mojo joins the list (D77; 24 languages since D78); verify runs it in WSL. Backfill main_mojo.mojo into
   the 248 folders that were complete, category by category in waves, before W16 and W17. Until then status.ts
   counts them as missing Mojo. Trial (04, 05, 07, 40; 11 folders) passes 24/24, gate 2026-12-16.
   08 (20), 02 (24), 12 (13), 15 (10), 10 (44), 20 (13), 21 (9), 22 (13), 30 (35), 31 (18), 32 (9) and 33 (5, D80)
   pass 24/24, gates 2026-12-17/18: 224/374 complete. Next: 06 (GUI folders may need owner calls).
2. D17 placeholders (2026-12-16, after W15): 7 main_rs hold the `fn delta_bearing` template (03: 3, 01: 4; one in
   01 may be a real Angle difference program) and 4 main_ts hold C code (`#include`; 03: 3, 01: 1). Replace them
   like missing languages as W16-W17 reach them. C68 may later lift D38; E1 is a later pass the owner chose.
3. After W17: P1, the faithfulPort/ and speedOptimized/ subfolders (D31). Not before every faithful port is done.

## Waiting on owner
- Nothing.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
