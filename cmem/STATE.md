# STATE: ProgrammingLanguageExamples

Updated: 2026-12-18, after W16 (03_FilesAndDataFormats); next is W17

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 24 languages (D78; TinyGo, D27, reuses main_go.go).
- 374 example folders in 19 categories (367 until the Compiler split, D53/D59). 273 pass in all 24 languages
  (W16 added 03, 2026-12-18); 01 (101) is W17, the last category.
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
1. M1 done (2026-12-18, 248 folders 24/24). H49 done (2026-12-18): GFDL `LICENSE`, MIT `scripts/LICENSE`,
   THIRD-PARTY-NOTICES.md, PROVENANCE.md beside copied data, `bun scripts/headers.ts` before each commit. W16 done
   (2026-12-18, 25 folders 24/24; D82 work folders, D83 gate answers). Next: W17 (01), when the owner says.
2. D17 placeholders (2026-12-16, after W15): the 03 ones are replaced (W16). Left in 01: 4 main_rs hold
   the `fn delta_bearing` template (one may be a real Angle difference program) and 1 main_ts holds C code
   (`#include`). Replace them like missing languages in W17. C68 may later lift D38; E1 is a later pass the owner chose.
3. After W17: P1, the faithfulPort/ and speedOptimized/ subfolders (D31). Not before every faithful port is done.

## Waiting on owner
- Nothing.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
