# STATE: ProgrammingLanguageExamples

Updated: 2026-12-15, after W12 (`02_StringsAndText`, 24 folders, 25 languages; not yet committed)

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 25 languages (18 until D26; TinyGo, D27, reuses main_go.go).
- 367 example folders in 19 categories; 147 pass in all 25 languages and are committed (04, 05, 07, 08, 10, 12, 15,
  20, 21, 22, 32, 33, 40; W11 is c4b97aa). 02's 24 folders pass too (gate 2026-12-15), uncommitted: 171 in all.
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
1. Commit W12 when the owner says so (the gate passed on all 24 folders; D50's extension then passed its own full
   verify). Then W13: 31_InterpretersParsersAndVMs. C68 may later lift D38.
   E1 (extend eleven thin demonstrations, open-work.md) is a later pass the owner chose.
2. D17 placeholders: 86 main_rs and 63 main_ts are templates; handle them folder by folder as categories come up.
3. After W17: P1, the faithfulPort/ and speedOptimized/ subfolders (D31). Not before every faithful port is done.

## Waiting on owner
- Q3 in open-work.md, when its categories come up.
- Two stray files that sub-agents wrote outside the repo (blocked from deleting them): `t.py` and `tmp_py` in the
  Git for Windows install folder (Git Bash's `/`). The owner deletes them by hand.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
