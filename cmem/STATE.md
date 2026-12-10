# STATE: ProgrammingLanguageExamples

Updated: 2026-12-09, after W6 (`12_TextProcessingAndWordGames`), committed to `move-in`

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 18 languages.
- 366 example folders in 19 categories; 83 complete (`04_ReportComponents`, `05_CodeQualityAndVerification`,
  `07_SoftwareLicensing`, `10_SortingAndSearching`, `12_TextProcessingAndWordGames`, `15_CombinatoricsAndPuzzles`,
  `33_ConcurrencyAndPerformance`, `40_NetworkingAndWeb`). Rosetta Code fetching works again (`scripts/rcfetch.ts`, 2026-12-09).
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
1. W7 `21_HashingChecksumsAndValidation` (9 folders).
2. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.

## Waiting on owner
- Q3 in open-work.md, when its categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
