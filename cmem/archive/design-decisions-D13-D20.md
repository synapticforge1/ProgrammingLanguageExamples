# design-decisions D13-D20 (archived)

Moved from design-decisions.md on 2026-12-18 to keep that file under its size limit; newest last.

- **D13 (2026-12-09): tasks whose point is a failure (Assertions).** verify needs exit 0 and fixed output, and a
  failed assertion aborts. The owner chose: assert the passing case (x == 42) and print one fixed line; the failing
  assert stays as a comment showing what failure looks like. Applies to the user-owned files too.
- **D14 (2026-12-09): tasks that ask for a test library (Test a function).** Test runners need extra files and
  per-language runners that verify does not have. The owner chose plain asserts in one runnable file per language,
  printing a fixed summary line; the header notes that the task asks for a test library.
- **D15 (2026-12-09): C, C++ and Zig run through `zig run`.** The endpoint protection agent scans each new exe and
  refuses one that is replaced or deleted before it has scanned it; a gcc-built exe was refused, then its path.
  The owner set `zig run` as the standard for these three languages: the exe stays in the Zig cache, which is
  inside the folder's build dir, and `scripts/clean.ts <folder>` removes it when the folder is finished.
- **D16 (2026-12-09): plotting tasks write an SVG file.** A window cannot be verified. The owner chose: every
  language writes the same `plot.svg` into the folder from the task's data (integer arithmetic, so the text is
  identical) and prints a fixed confirmation line; the user's GUI plot programs are changed to do the same.
- **D17 (2026-12-09): template placeholders under user-owned names.** 86 `main_rs.rs` files are the "delta bearing"
  program (`fn delta_bearing`, from Angle difference between two bearings) and 63 `main_ts.ts` files are the
  pasted Ackermann C code. The owner ruled them placeholders: such a file is replaced like a missing language,
  with the normal header. The bearing program stays the user's own in `AngleDifferenceBetweenTwoBearings`.
- **D18 (2026-12-09): timing tasks (folder 33).** Timings differ on every run. The owner chose: each program
  prints only what is the same every run (results and a fixed line) on stdout, and the measured times go to
  stderr, which verify ignores. These folders get a normal `expected_output.txt` and pass like any other.
- **D19 (2026-12-09): the owner's own benchmarks (`33_ConcurrencyAndPerformance/_SpeedTest`).** Not Rosetta Code
  tasks, so no ATTRIBUTION.md; they get all 18 languages under D18. Looping still builds the 1,000,000-number
  string but prints a short summary of it, not the string (about 6.9 MB). Calc_N keeps its n values. The
  `SpeedTest` archive folder (no `main_` files) stays as it is. Header line 1: `Original benchmark from this
  collection (not a Rosetta Code task): <name>`; line 2 as usual, from main_py.py or "Existing ... version".
- **D20 (2026-12-09): per-folder verify exceptions.** `_SpeedTest/_Calc_N` keeps n = 100..600 (about 1e11 steps).
  The owner chose exceptions over a smaller workload: `scripts/lib/exceptions.ts` gives that folder a 300 s timeout
  (WASM, which has no threads, takes about 143 s) and exempts Nu, whose interpreter would take hours. verify reports
  an exempt language as `exempt`, which counts as passing. Any new exception needs the owner's approval. The folder's
  stale compiled `main_ts.js` was deleted on the owner's word.
