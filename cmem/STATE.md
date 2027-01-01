# STATE: ProgrammingLanguageExamples

Updated: 2027-01-01, after the security and privacy fixes (D99); every category is done

## Version
- Released: nothing; `main` holds the collection since 2026-12-31; the speed tests (`speedtest-languages`) were merged 2027-01-01
- Working branch: none; start a new one from `main` for the next change (`security-fixes`, D99, was merged 2027-01-01)

## Now
- Rosetta Code examples, one folder per task, each to hold a verified program in 24 languages (D78; TinyGo, D27, reuses main_go.go).
- 384 example folders in 19 categories, all complete in 24 languages (the last four are the speed tests of D94).
- Checked on Windows (all outside 01) and on a Mac, mac-arm64 (all outside 06; Windows-only parts: open-work.md). 01 was
  only run on the Mac. RISC-V Ubuntu is a new target (D88), not run yet.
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
1. Mac: settle the Windows-only programs and run 06 (open-work.md).
2. RISC-V: find which toolchains exist there, then run verify (open-work.md).
3. G1: the webview library in the GUI examples of all languages (open-work.md).
4. Later, when the owner says: E1, N1, P1, then B1 (open-work.md). C68 may lift D38.

## Waiting on owner
- Nothing.

## Read next
- working-rules.md: before any change
- open-work.md: the category order and open questions
