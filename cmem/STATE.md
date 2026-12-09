# STATE: ProgrammingLanguageExamples

Updated: 2026-12-09, after W2 (`05_CodeQualityAndVerification`), committed on `move-in`

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 18 languages.
- 365 example folders in 19 categories; 49 complete (`07_SoftwareLicensing`, `10_SortingAndSearching`,
  `40_NetworkingAndWeb`, `05_CodeQualityAndVerification/TestAFunction`). Rosetta Code fetching works again (`scripts/rcfetch.ts`, 2026-12-09).
- 2026-12-09: moved here from the old examples folder (D11), which is now deleted; scripts in `scripts/`,
  memory in `cmem/`. The working tree is LF. The gate passed on all 47 complete folders.
- `scripts/verify.ts` now builds C# before running it (`dotnet run` put rebuild warnings into the output).

## Review
- Run for: none in progress
- Position: not applicable
- Open issues: 0
- Platforms passed: not applicable

## Next
1. W2 is committed. `Assertions`: 17 of 18 pass; main_c builds, but the endpoint protection
   agent (Datto AV) refuses to run its exe ("Permission denied"; other C exes run). Re-verify once the owner
   has dealt with it; do not work around the agent.
2. W3 `04_ReportComponents` (5 folders): `bun scripts/rcfetch.ts 04_ReportComponents` first.

## Waiting on owner
- Q2 and Q3 in open-work.md, when their categories come up.
- Assertions main_c: the security agent blocks the compiled exe (allow it, or report a false positive).

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
