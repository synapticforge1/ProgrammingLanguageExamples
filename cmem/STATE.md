# STATE: ProgrammingLanguageExamples

Updated: 2026-12-14, R1 finished (`40_NetworkingAndWeb` last): all 92 finished folders in 25 languages

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 25 languages (18 until D26; TinyGo, D27, reuses main_go.go).
- 367 example folders in 19 categories; 92 pass in all 25 languages (04, 05, 07, 10, 12, 15, 21, 33, 40; committed).
- 2026-12-09: moved here from the old examples folder (D11), which is now deleted; scripts in `scripts/`,
  memory in `cmem/`. The working tree is LF. The gate passed on all 47 complete folders.
- `scripts/verify.ts` builds C# before running it, and runs C, C++ and Zig with `zig run` (D15). Owner-approved
  per-folder exceptions (timeout, exempt languages) are in `scripts/lib/exceptions.ts` (D20).

## Review
- Run for: none in progress
- Position: not applicable
- Open issues: 0
- Platforms passed: not applicable

## Next
1. W8: 22_EncodingAndCompression (13 folders), all 25 languages at once, then W9 onward.
2. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.
3. After W17: P1, the faithfulPort/ and speedOptimized/ subfolders (D31). Not before every faithful port is done.

## Waiting on owner
- Q3 in open-work.md, when its categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
