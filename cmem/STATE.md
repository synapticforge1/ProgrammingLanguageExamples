# STATE: ProgrammingLanguageExamples

Updated: 2026-12-09, after W7, the 24-language setup (D26) and TinyGo (D27), committed to `move-in`

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 25 languages (18 until D26; TinyGo, D27, reuses main_go.go).
- 367 example folders in 19 categories; 92 complete (`04_ReportComponents`, `05_CodeQualityAndVerification`,
  `07_SoftwareLicensing`, `10_SortingAndSearching`, `12_TextProcessingAndWordGames`, `15_CombinatoricsAndPuzzles`, `21_HashingChecksumsAndValidation`,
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
1. R1: add C3, Odin, D, F# script, AssemblyScript and Grain to the 84 remaining finished folders (D26; 04, 05, 07 done), then W8.
2. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.

## Waiting on owner
- Q3 in open-work.md, when its categories come up.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
