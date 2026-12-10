# STATE: ProgrammingLanguageExamples

Updated: 2026-12-09, paused for the day in R1 of `10_SortingAndSearching` (32 of 44 folders done and committed)

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 25 languages (18 until D26; TinyGo, D27, reuses main_go.go).
- 367 example folders in 19 categories; 92 pass in the 18 original languages (04, 05, 07, 10, 12, 15, 21, 33, 40).
  With all 25 languages: 04, 05, 07 (committed) and 32 folders of 10 (committed, gate passed). Rosetta Code fetching works again (`scripts/rcfetch.ts`, 2026-12-09).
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
1. Committed as part 1: 32 folders of `10_SortingAndSearching`, the JRMHybridSort conversion (D29: 18 files
   changed, expected_output.txt added), D29 in `scripts/verify.ts`, `scripts/lib/exceptions.ts`, cmem. The gate passed
   32/32. Finish folders 33-44 of 10 (open-work.md, R1), gate the category, then ask the owner to commit part 2.
2. Then R1 for 12, 15, 21, 33, 40 (52 folders left in all), then W8.
3. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.

## Waiting on owner
- Approval to commit part 2 of category 10 once it is finished.
- Q3 in open-work.md, when its categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
