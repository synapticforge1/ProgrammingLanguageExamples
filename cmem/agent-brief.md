# agent-brief.md — the brief for a sub-agent completing example folders

Covers: what a sub-agent does with the folders it is given, and what it reports. Last verified 2026-12-09.
Give a sub-agent this file, `working-rules.md` and `toolchains.md`, plus its folder list and any folder-specific spec.

## Before starting

- Work only in the folders you are given. Create no files there other than `main_*` and `expected_output.txt`.
- Use the scratch folder the main session names, set as `PLE_WORK_DIR`, for all build output and throwaway files.
- Fetched Rosetta Code solutions are in `$PLE_WORK_DIR/rc_code/<Folder>/<lang>.md` (code blocks and the page's
  output) with `_task_*.wiki` (the task text), written by `bun scripts/rcfetch.ts <pathPrefix>`.
  Do not fetch rosettacode.org yourself.

## Steps per folder

1. Read the task text, every file in the folder and the rc_code files. Old `TaskName_<lang>.*` files are often
   real Rosetta Code copies (most old `_c.c`, `_py.py`, `_rs.rs`); others are placeholders.
2. Decide the shared data and output (working-rules.md, "Output"). Prefer the data of an existing `main_py.py`.
3. Write `expected_output.txt`, then each missing `main_<lang>` file, with the header working-rules.md gives.
   Promote a working old file by building on it rather than rewriting it.
4. Iterate with `bun scripts/verify.ts <folder> <lang>` until each language passes.
5. Write files with LF line endings. Run the full `bun scripts/verify.ts <folder>`, then `bun scripts/cleanup.ts <folder>` (a dry run) and
   `bun scripts/cleanup.ts <folder> --run`. Never delete repository files any other way.
6. Run `bun scripts/clean.ts <folder>` and delete every throwaway file you made.

## Never

- Fake a pass, for example by printing hard-coded output instead of computing it.
- Work around a quirk of a system, CPU or toolchain version without a `Note (...)` comment there (working-rules.md, D87).
- Label a user-owned file "Based on" or "Transliterated"; its origin is unknown.
- Edit ATTRIBUTION.md, touch another folder, or commit.

## Report (compact, per folder)

- The verify summary line.
- Which languages came from Rosetta Code, from old RC copies, by transliteration or from the task text.
- Anything not passing and why; languages that cannot do the task fully and what they do instead.
- Every change made to a user-owned `main_py`, `main_rs` or `main_ts`, exactly.
- What cleanup deleted and kept.

## R1 (adding the six D26 languages to a finished folder)

- Never change `expected_output.txt` or an existing `main_*`; if a new language cannot match, stop and report.
- Start from the RC solution where `rc_code` has one (`Based on` / `Adapted from ... updated for ...`); otherwise
  `Transliterated from main_<x> (Rosetta Code has no <Language> solution)`. Say "F#", not "F# script".
- Grain: data files through WASI calls with `--dir .` (working example:
  `07_.../TextProcessing_MaxLicensesInUse/main_grain.gr`). No threads under WASI: say so and report.
- Finish with the full verify (all 24 keys) and `git status --short <folder>` showing only the six new files.

## W steps (a whole category in all 24 languages, one sub-agent per folder; W8 onward)

- Run `bun scripts/rcfetch.ts <category>` first; read D13-D34. main_py.py's output decides expected_output.txt if it
  matches the RC task (D5); fix user files with the smallest change and report it exactly; stop and report when a
  user file solves another task, needs a device (sound, GUI) or unavailable data: those need an owner decision.
- User-owned py/rs/ts get the standard two header lines (after Rust frontmatter), plus `Changed (Dnn): ...` when an
  owner decision changed them. Check every one before the commit; agents often skip unchanged files.
- Sources per language as in R1. Byte-exact UTF-8 stdout (Java/Kotlin PrintStream, C#/F# OutputEncoding, py reconfigure).
- Full verify before `cleanup.ts --run`; cleanup deletes old copies only after their main_ file passes. cleanup reads
  only the last verify result, so a single-language verify before it keeps old copies: run the full verify, then
  cleanup, then the full verify again.
- Lessons from W11-W12 (put them in each brief): export PLE_WORK_DIR in every command and write throwaway files only
  under `$PLE_WORK_DIR/tmp` (Git Bash's `/` is the Git install folder, and deleting there is blocked); header line 2
  ends with "See ATTRIBUTION.md." (cleanup keeps any old file a main_ file names outside such a line); "Based on"
  only when rc_code has that language; keep RC code instead of swapping in a nicer API (R1). Never redirect output to
  `/` or a path like `/tmp_x`: three W13 agents left files in the Git install folder that way (W13b and W14
  agents did it again when PLE_WORK_DIR was unset: export it first in every command). GUI work (W14): a Go program
  that opens a Win32 window calls runtime.LockOSThread() first or hangs now and then; WebView2 runs collide, so
  serialize GUI runs with `until mkdir "$PLE_WORK_DIR/tmp/gui.lock"; do sleep 5; done` ... `rmdir`; start a
  self-close timer when the event loop starts, not before (building a webview can take longer than the timer).
- Lessons from W15: each agent uses its own `$PLE_WORK_DIR/tmp/<Folder>/` (agents sharing tmp emptied each other's
  files); never run bare `python`, `python3` or `py` (a Windows stub opens the Microsoft Store on the owner's
  screen; use `pixi exec --spec python=3.14 python` or `bun -e`); never search the whole disk (`find /` ran on in
  the background); a library-dependent float prints by D74 (14 significant digits, ties to even: TypeScript toPrecision/
  toFixed, Dart, Java/Kotlin String.format, C++ std::format, V strsci and Zig {e} round a tie up); an owner input
  loop stays and verify feeds stdin.txt (D64, D75); any owner-file change no D-number covers still gets a Changed line.
- Mojo 1.2 (M1 trial, 2026-12-16): the conda-script block comes right after header line 2, any third header line
  after the block; `def main() raises:` when anything can raise; `len()` of a String does not compile (use
  `.byte_length()`, `len(s.codepoints())`); slices are `s[byte=a:b]` and need `String(...)` to be stored, as do
  `split()` pieces; annotate list literals (`var xs: List[String] = [...]`); `List.copy()` to copy; no regex, CSV,
  URL or HTTP library (cut text with `find`, read saved pages, say so); `std.testing.assert_equal`/`assert_true`
  for assertions; no Python interop.
- Mojo 1.2 (M1 08_DataStructures, 2026-12-17): linked lists and trees are parallel lists inside a
  `(Copyable, Movable)` struct, linked by index with -1 for none; no global `var`, keep state in a struct;
  `x[i] = f(...)` where `f` appends to the list `x` silently loses the write: compute into a local `var` first;
  `print(..., file=stderr)` with `from std.sys import stderr`; `s.as_bytes()` iterates bytes; `comptime N = 25`
  for constants. Run rcfetch before writing "Rosetta Code has no Mojo solution".
- Mojo 1.2 (M1 02, 2026-12-17): `"a {} b".format(x)` and t-strings `t"a {x}"` exist (they raise); `endswith`,
  not `ends_with`; `startswith(prefix, start)`; `upper()`/`lower()` exist; `repr(s)` quotes a String like Python;
  `s = String(s[byte=0:i])` is an aliasing error (slice into a new `var` first);
  `sort(list)` is a builtin, no import; `String(unsafe_from_utf8=bytes)` from a `List[UInt8]`;
  `", ".join(list)` on a `List[String]` or a `List[Int]` (no helper);
  `sort(xs, cmp_fn=f)` with a plain `def f(a, b) -> Bool` (not on a
  Dict entry: copy, sort, store back); `splitlines()` also splits at TABs (use `split("\n")`);
  `String(xs)` of a `List[Int]` (nested too) prints like Python; `List[String]` prints unquoted;
  no `ljust`/`rjust`/`center`; a `cmp_fn` cannot raise (try/except inside);
  `sort` is unstable by default: `sort[stable=True](xs, cmp_fn=f)` matches Python on ties;
  `String(Float64)` prints the shortest form like Python (`4.58`, `12.0`); `std.random` has seed/shuffle;
  no format spec (`{:.6f}` fails), `round(x, 6)` drops trailing zeros. Test the stdlib before hand-writing a
  workaround.
- Mojo 1.2 (M1 10, owner 2026-12-17): no public threads, tasks or async. Where the Python uses threads or timers,
  write one loop that sleeps until each wake-up time (`perf_counter_ns`, `sleep` from `std.time`) and note it in
  the header, as `10_.../SortingAlgorithms_SleepSort/main_mojo.mojo` does.
- Mojo 1.2 (M1 20, 2026-12-17): no BigInt, but `Scalar[DType.uint256]` exists (`20_.../RSA-Encryption` uses it
  with a shift-and-add mul_mod); `pow` takes no modulus; `rstrip()`/`rstrip(chars)` exist; `xs.extend(ys^)` or
  `ys.copy()`; a comptime `List[String]` cannot be indexed at runtime (build it in a `def`). A folder that is
  not an RC task and has no ATTRIBUTION.md gets line 2 `# Transliterated from main_py.py.`
- Mojo 1.2 (M1 21, 2026-12-17): `atol(s, 36)` parses any base like `int(s, 36)`; `print(xs)` of a `List[Bool]`
  prints like Python; slices past the end crash (no clipping) and strings have no `[::-1]`; no hashlib (MD5,
  SHA-1, SHA-256 are hand-written; `UInt32` arithmetic wraps); `List[T](length=n, fill=x)`.
- Mojo 1.2 (M1 22, 2026-12-17): Dict literals work (`def f() -> Dict[String, String]: return {"a": "b"}`;
  `d.get(k, default)`; `d[k]` raises); `hex()`, `bin()`; plain `sort()` on `List[String]`; `std.base64` has
  `b64encode(Span(bytes))` and `b64decode(s)` (a `List[UInt8]`); `open(p, "wb")` is rejected: use "w" with
  `f.write_bytes(list)`.
- Mojo 1.2 (M1 30, 2026-12-17): nested `capturing` defs close over outer vars, but cannot recurse, be stored,
  returned or passed as arguments; function parameters need `thin` (`f: def(Int) thin -> Int`); list
  comprehensions exist, generators do not; typed variadics `*args: String` (no `f(*list)` splat); tuple
  returns and `var a, b = f()`; `Pointer(to=x)`, `ArcPointer`; `__getattr__`; traits + generics (no
  inheritance); `std.reflection` (`reflect[T]` fields only, `source_location()`), `std.complex`; non-ASCII
  identifiers only in backticks; Writable needs `write_to`. Naming per the stdlib style guide: `comptime`
  values are snake_case. Stdin: `input()` loses lines after the first; read all of stdin with
  `std.sys.stdin.read_bytes` (`30_.../TruthTable/main_mojo.mojo`).
- Mojo 1.2 (M1 31, 2026-12-17): `**` works on Int and Float64 (never a multiply loop); `List[UInt8](s.as_bytes())`
  copies bytes and `String(s[byte=i:j])` cuts a substring (no byte-copy helpers); struct methods and top-level
  defs may recurse (only nested defs cannot), so AST walkers are methods on a struct of parallel lists; no eval
  (RuntimeEvaluation: a small evaluator, as main_rs.rs); `self.m(self.field)` on a `mut self` method is an
  aliasing error (copy into a local first). Every option of the Python (`--debug`, an output file) is kept.
- Mojo 1.2 (M1 32, 2026-12-17): FFI is native: `OwnedDLHandle(path).call["f", Int32](ptr)` loads a .so;
  `external_call["mmap", Int](...)` and a `Pointer(to=slot).unsafe_bitcast[FnType]()[]` run machine code;
  `std.subprocess.run` (stdout only) reaches Windows from WSL; `std.os.listdir`, `getenv`. Heap memory:
  `alloc(Layout[Int](count=n))`, `.unsafe_ptr()`, `p[unsafe_offset=i]`, `dealloc(m^)` (old `alloc[Int](n)` is
  deprecated). List slices are views: copy two slices of one list before one call. SystemTime uses Python `time` (D79).
- Mojo 1.2 (M1 33, 2026-12-18): parallel work uses native POSIX threads (D80): an `abi("C")` worker, one result
  slot per thread in an `alloc(Layout[Int](...))` block, `pthread_create`/`pthread_join` via `external_call`,
  `num_logical_cores()`; `Pointer[Int, MutAnyOrigin](unsafe_from_address=arg)` reads the slot. Timing loops need
  `std.benchmark.keep(result)` or the call is optimised away. Generators become a state struct.
- Mojo 1.2 (M1 06, 2026-12-18): GUI programs call GTK or libX11 natively (D81) through `std.ffi.OwnedDLHandle`,
  never tkinter. Signal callbacks are top-level `abi("C")` defs passed directly. Keep each library handle in use
  until all teardown is done (OpenGL crashed in XCloseDisplay until a later glGetError kept libGL alive). Program
  arguments reach Mojo only after `--` (verify adds it: `pixi run --script` reads `-c` as its own flag).
- Lessons from W16 (file I/O, D82): a program that writes works in a fresh `work_<key>/` and removes it with a
  retry helper (50 tries, 20 ms apart): Windows can hold a just-deleted file, so removal fails with "directory not
  empty" and even an existence check can throw (count that as "still there"). The helper never calls itself; after
  the loop it raises. Close every handle before removal (V's `os.create`). Run the full verify 3 times in a row and
  check `ls -a` for `work_*` after each. Report old outputs and `reset.py` as "Leftovers to delete" and data files
  under "Data file sources" (copied data gets a PROVENANCE.md). WASI: rights 24576 to create in the preopened
  folder, oflags 9 to create and truncate, an 8-aligned filestat buffer. Odin `os.remove_all` is unreliable
  (remove one by one); TinyGo lacks `File.WriteAt`/`ReadAt` (Seek, Write, io.ReadFull); valac does not link `-lm`;
  Rust chrono `to_rfc3339_opts(Micros)` matches Python; a `main_rs.rs` must start with `---` for verify to find its
  frontmatter. Mojo: no XML or JSON in std (Python interop, D79); `open(p, "rw")` reads and writes without
  truncating; `NamedTemporaryFile(mode="rw", delete=False)`; `String(b).lower()` for Python-style booleans.
