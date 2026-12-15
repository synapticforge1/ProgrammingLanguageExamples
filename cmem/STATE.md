# STATE: ProgrammingLanguageExamples

Updated: 2026-12-15, after W11 (`32_OSSystemAndInterop`, 9 folders, 25 languages; not yet committed)

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 25 languages (18 until D26; TinyGo, D27, reuses main_go.go).
- 367 example folders in 19 categories; 147 pass in all 25 languages (04, 05, 07, 08, 10, 12, 15, 20, 21, 22, 33, 40
  committed; 32 passes, uncommitted until the owner says commit).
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
1. Commit W11 when the owner says so (gate passed 2026-12-15 on all 9 folders; D37-D46, verify/cleanup changes).
   Then W12: 02_StringsAndText (agent-brief.md, "W steps"). C68 may later lift D38.
   E1 (extend eleven thin demonstrations, open-work.md) is a later pass the owner chose.
2. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.
3. After W17: P1, the faithfulPort/ and speedOptimized/ subfolders (D31). Not before every faithful port is done.

## Waiting on owner
- Q3 in open-work.md, when its categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
