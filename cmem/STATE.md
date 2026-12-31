# STATE: ProgrammingLanguageExamples

Updated: 2026-12-31, after W17 (01_Mathematics); every category is done

## Version
- Released: nothing; `main` has GitHub's initial commit only
- Working branch: `move-in` (created 2026-12-09; the moved collection is committed there, not pushed)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 24 languages (D78; TinyGo, D27, reuses main_go.go).
- 374 example folders in 19 categories, all complete in 24 languages (W17 added 01, 101 folders, 2026-12-31).
- W17 was done and checked on a Mac (mac-arm64). The folders outside 01 were gated on Windows; on the Mac only V and Nu were
  run there so far. RISC-V Ubuntu is a new target (D88), not run yet.
- Quirks of languages and systems are listed in `KNOWN-ISSUES.md` (D87). Outputs that differ per system: D89.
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
1. Run every finished folder outside 01 in all languages on the Mac, and fix or record what differs (open-work.md).
2. RISC-V: find which toolchains exist there, then run verify (open-work.md).
3. Later, when the owner says: E1, N1, P1 (open-work.md). C68 may lift D38.

## Waiting on owner
- Nothing.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
