# STATE: ProgrammingLanguageExamples

Updated: 2026-12-09, after W1 (`07_SoftwareLicensing`), committed on `move-in`

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 18 languages.
- 365 example folders in 19 categories; 48 complete (`07_SoftwareLicensing`, `10_SortingAndSearching`,
  `40_NetworkingAndWeb`). Rosetta Code fetching works again (`scripts/rcfetch.ts`, 2026-12-09).
- 2026-12-09: moved here from the old examples folder (D11), which is now deleted; scripts in `scripts/`,
  memory in `cmem/`. The working tree is LF. The gate passed on all 47 complete folders.
- `scripts/verify.ts` now builds C# before running it (`dotnet run` put rebuild warnings into the output).

## Review
- Run for: none in progress
- Position: not applicable
- Open issues: 0
- Platforms passed: not applicable

## Next
1. W2 `05_CodeQualityAndVerification` (2 folders): `bun scripts/rcfetch.ts 05_CodeQualityAndVerification` first.

## Waiting on owner
- Q2 and Q3 in open-work.md, when their categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
