# toolchains.md — how each language is built and run, and what to write for it

Covers: the toolchain versions `scripts/verify.ts` uses and the language notes a writer needs. Last verified 2026-12-09.
Machine facts (install locations, environment names) are in `local/environment.md`, not here.

## Build and run (as scripts/verify.ts does it)

| key | toolchain | how verify runs it |
| --- | --- | --- |
| c | Zig 0.17 (Clang) | `zig run -O ReleaseFast -cflags -std=c17 -- main_c.c -lc` |
| cpp | Zig 0.17 (Clang, libc++) | `zig run -O ReleaseFast -cflags -std=c++23 -- main_cpp.cpp -lc++` (std::print works) |
| dart | Dart 3.14 | `dart run` |
| go | Go 1.27 | `go run` |
| tinygo | TinyGo 0.45 (go1.27) | `tinygo build`, then run; builds `main_tinygo.go` if present, else `main_go.go` (D27) |
| kt | Kotlin 2.5 | `kotlinc -include-runtime`, then `java -jar` (about 10 s; verify it near the end) |
| java | Java 25 | `java main_java.java` (single-file launch) |
| py | Python 3.14 | `pixi exec --spec python=3.14 [--spec <dep>] python`; PEP 723 deps become `--spec` |
| rs | Rust nightly 1.101 (Mac: 1.102) | a temp Cargo project; frontmatter `[dependencies]` becomes its manifest |
| zig | Zig 0.17 | `zig run -O ReleaseSafe main_zig.zig` |
| swift | Swift 6.4 | `swiftc -O` inside WSL Ubuntu (swiftly); on a Mac, Apple's `/usr/bin/swiftc` (swiftly's may be too old) |
| cs | .NET 10 LTS (D30) | `<sdk>/dotnet.exe build main_cs.cs`, then `run --no-build` (file-based app); verify sets DOTNET_ROOT to that SDK and clears MSBuildSDKsPath (D28) |
| v | V 0.5.3 (D86; Windows still needs the update from 0.5.2) | `v -o`; off x64 with `-cflags -ffp-contract=off` (Vala: `-X`), or fused multiply-add changes the last digits; Go: `float64(a * b)` |
| ts | Bun 1.5, Node 22 (D92) | `bun run`; with `VERIFY_TS=node`: `node --experimental-strip-types` |
| wasm | wabt + wasmtime | `wat2wasm`, then `wasmtime run --dir .` (WASI preview 1) |
| jl | Julia 1.13 | `julia --startup-file=no` |
| nu | Nu 0.118 | `nu --no-config-file` |
| vala | Vala 0.56 | `valac` inside WSL Ubuntu, from a micromamba environment; on a Mac, `valac` on PATH (Homebrew) |
| c3 | C3 0.8.7 (0.8.6 until 2026-12-11) | `c3c -q compile-run -O2 main_c3.c3 -o <build>/c3` |
| odin | Odin nightly 2026-12 | `odin build main_odin.odin -file -o:speed -out:<build>/odin.exe`, then run it |
| d | LDC 1.43 | `ldc2 -O -of=<build>/d.exe`, then run it (ldc2 has no PATH shim; `scripts/lib/paths.ts` finds it, `PLE_LDC2` overrides) |
| fsx | F# 10 (.NET 10 LTS, D30) | `<sdk>/dotnet.exe fsi --quiet main_fsx.fsx` |
| mojo | Mojo 1.2.0 (D77) | inside WSL Ubuntu: `~/.pixi/bin/pixi run --quiet --experimental --script main_mojo.mojo` (the file's conda-script block); on a Mac, the same with `pixi` on PATH |
| grain | Grain 0.7.3 | `grain compile --release` on a copy in the build dir (it writes .gro files and target/ beside it), then `wasmtime run --dir .` |

## Running one file, and VS Code's Code Runner (D97)

`bun scripts/verify.ts --run <folder>/main_<lang>.<ext>`. For the run button, `.vscode/settings.json` in the repository root (open that
folder in VS Code):

```json
{
  "code-runner.executorMapByGlob": {
    "main_*.{c,cpp,c3,cs,d,dart,fsx,go,gr,java,jl,kt,mojo,nu,odin,py,rs,swift,ts,v,vala,wat,zig}":
      "bun \"$workspaceRoot/scripts/verify.ts\" --run $fullFileName"
  },
  "code-runner.runInTerminal": true
}
```

## Systems and native libraries (D85)

- verify finds the system each language runs on and prints it: `win-x64`, `win-arm64`, `mac-x64`, `mac-arm64`,
  `linux-x64`, `linux-arm64`, `linux-riscv64`. On Windows, Swift, Vala and Mojo run in WSL, so theirs is `linux-*`.
- Each system has its own folder in the build dir. Programs get its path as EXAMPLE_BUILD_DIR and its name as
  EXAMPLE_SYSTEM. A `library` entry in `scripts/lib/exceptions.ts` is built into it from one C source:
  `<name>.dll` on Windows, `lib<name>.so` elsewhere (dlopen on a Mac accepts .so).
- No shared `system` module: use the language's built-in check, or compile-time selection inside the one `main_` file
  when an API exists on one system only (Go: `#ifdef` in the cgo comment, which needs a C compiler; C3: `@feat(WIN32)`).
- TinyGo's own macOS SDK has no `dlfcn.h` or `dlopen`: declare the functions in the cgo comment; verify links with
  `-undefined dynamic_lookup` (Mac, `library` folders only). Its `static` cgo functions returning a pointer were defined twice
  there (0.45), so those two are not static.

- A library that must be installed (D98): `systemLibrary` in `scripts/lib/exceptions.ts`. GMP: macOS `brew install gmp pkgconf`, Ubuntu
  `apt install libgmp-dev pkg-config`. GMP's `_ui` functions take 32 bits on Windows: use `mpz_import` for 64.

## Language notes

- Git: the repository sits on the exFAT drive, where git's default geometric repack fails after commits
  ("renaming pack ... File exists", "could not write multi-pack-index"). Use the workspace fix (its machine-setup.md):
  `git gc --prune=now`, then `git config --local maintenance.strategy gc` in every clone (set here 2026-12-10).

- C, C++ and Zig run through `zig run` (D15, 2026-12-09): all 50 complete folders passed. C and C++ use ReleaseFast
  (like -O2); ReleaseSafe would add undefined-behaviour traps that gcc builds never had.

- C3 0.8.6/0.8.7: braces are required around if/else branches; no `isz` (use `int`/`sz`); stdlib quicksort is quadratic on
  equal keys (use mergesort for large data).
  `std::math::bigint` mod_pow crashes in 0.8.7 (access violation in barrett_reduction): write square-and-multiply with
  `%` instead (20 RSA-Encryption).
  `list.set(j + 1, x)` with an `int` index needs a cast to `sz`.
- F# 10: `AggressiveOptimization` is dropped silently (use `let inline`); `List.concat` rejects an array of ResizeArray; use `Seq.concat |> List.ofSeq`.
- Grain 0.7.3: `/` on Number gives a rational (use `Number.trunc` for indices); `%` and big division fail past 64
  bits (use 32-bit limbs; 20 RSA-Encryption); `List.sort(compare=f, l)` with a named
  argument; no string join (write a helper); `Array.sort` and `List.sort` are too slow or run out of memory near 1e6.
  32-bit ops are operator forms (`Uint32.(+)(a, b)`, `Uint32.(&)`, `Uint32.(>>>)`; no `Uint32.add`). Uint32 and
  Number values are heap-boxed: for millions of hashes use `runtime/unsafe` WasmI32 and Memory (21 ParallelBruteForce,
  miniMiner), and say why in the header.
  It has a big integer: `from "bigint" include BigInt`, literals like `10t` (01 Pi). `Number.tan` is wrong from 0.674 to 0.896 (gives 1):
  use sin / cos.
- Odin nightly 2026-12: `os.read_entire_file` is gone; use `os.read_entire_file_from_path(name, context.allocator)`.
  The variable of an `#unroll for` is no compile-time (`$`) argument; use a procedure that calls itself with `n - 1` under `when`.
- Integer division by zero traps on x64 only: ARM gives 0 and RISC-V gives -1 (C, C++; 01 DetectDivisionByZero).
- Java: `public class Main` with `public static void main(String[] args)`.
- C and C++ for Linux: a program that uses `strdup`, `usleep` or another POSIX function starts with `#define _DEFAULT_SOURCE`;
  plain `char` is unsigned on ARM and RISC-V Linux, so -1 needs `signed char`. Check from any system:
  `zig cc -target riscv64-linux-gnu -std=c17 -fsyntax-only main_c.c` (a "failed to rename" line only means no object was made).
  Run it from a scratch folder: on macOS it leaves an empty `a.out` in the current one.
- Python, Julia, Dart, TypeScript: standard library only in new files, except speed tests (D96) (`using Printf` is fine in Julia).
- Rust: a plain `fn main` file; external crates only through the cargo-script frontmatter.
- C#: top-level statements; a `static` local function declared before use is fine. First build takes 10-20 s. A rebuild prints warnings to stdout, so verify builds first.
- .NET: verify runs scoop dotnet-sdk-lts's `dotnet.exe` directly (`DOTNET` in `scripts/lib/paths.ts`, `PLE_DOTNET_ROOT`
  overrides). The .NET 11 SDK (scoop dotnet-sdk) was removed 2026-12-11; its `dotnet11` shim is broken. Plain `dotnet`
  (Program Files) has runtimes only, no SDK.
- Mojo 1.2.0: where last digits count, the entrypoint line is `mojo --fp-mode contract=off ${SCRIPT}`; the fixed array is `Array[T, n](fill=...)`, without an import; `InlineArray` is gone.
- Speed tests (folders below `33_.../SpeedTest/`, D95): verify adds `-prod` for V and `-X -O2` for Vala; C# files carry
  `#:property Optimize=true`.
- V: `fn main()`; `arr.map(it.str()).join(' ')`.
  From V 0.5.3 `int` is 64 bits wide: write `int(i32(x))` to read a 32-bit value that can be negative.
  Also from 0.5.3: the `json` module is gone (`x.json2`: `json2.encode`, `json2.decode`); a line that starts with `+` or `-` at
  the same indentation is a new statement (`+ a * b` is dropped silently); `const x := 1` fails, write `=`. V runs a function named
  `cleanup` (and `init`) by itself: do not give one to `at_exit`.
- Nu: top-level statements; `++=` copies the list (use `generate`); `mut` variables change inside `while`/`for` but not inside closures (`each {}`);
  print with `print`. From Nu 0.118 ranges only count up: `7..0` is empty without an error, so write `(0..7 | reverse)`
  (0.117 counted downward); `from csv` gives strings, so add `into int`. Read stdin with `^findstr "^"` on Windows and
  `^cat` elsewhere, chosen by `$nu.os-info.name`. Floats within 2.2e-16 compare as equal
  (`1e-16 == 0` is true): scale small values up before a test.
- Vala: GLib only (no libgee in conda-forge); `void main()`, `print("%s\n", ...)`. verify links libm (`-X -lm`) since
  2026-12-31, so use `Math.sqrt` etc.; older files load `libm.so.6` with dlopen, falling back to `dlopen (null, 2)` on a Mac.
  Write control characters as `"\x04"`, not `"\u0004"`: clang (Mac) rejects the latter in the generated C.
- Swift: Linux Foundation only (no Darwin, no UIKit). Swift has never worked fully on native Windows here.

## Zig 0.17 stdout (the old `std.fs.File.stdout()` is gone; `std.debug.print` goes to stderr)

```zig
pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{d}\n", .{42});
    try w.flush();
}
```

Allocator: `init.gpa` or `init.arena.allocator()`. When unsure of an API, grep Zig's own `lib/std`.

## WASM (hand-written WAT)

- Copy the structure of `10_SortingAndSearching/SortingAlgorithms_BubbleSort/main_wasm.wat`: import
  `wasi_snapshot_preview1.fd_write`, export `memory` and `_start`, buffer output via `$putc` / `$put_int`, `$flush` once.
- Add `$put_str` from a data segment, or float and i64 printing, as needed. Fixed input goes in a `(data ...)`
  segment with the decoded values in a comment. Header comments use `;;`.
- Files are read with `path_open` on the preopened directory (fd 3), `fd_read`, `fd_close`.
- Where WASI preview 1 cannot do the task (threads, timers, GUI, network), write the closest faithful
  single-threaded version and say so in the header.

## GUI (W14, 2026-12-16; D100, 2027-01-01)
- The four window folders of 06 use the webview library: `webview: true` in exceptions.ts makes verify build it from
  `ThirdParty/webview` and link it, or give its path as EXAMPLE_LIBRARY. `webviewSource` adds a C++ file of the folder to it.
  A bound function gets the page's arguments as a JSON list; pass the window as its last argument, so no global is needed.
  Dart never runs on its program's first thread, which a Mac wants: it starts `webview-host` (EXAMPLE_WEBVIEW_HOST, D101) instead.
- WSLg works for Swift and Vala windows: no GTK or X11 headers in WSL, so programs dlopen libX11.so.6, libGL.so.1
  or libgtk-3.so.0. WSLg's window manager ignores minimize and move requests (D69).
- The TypeScript window programs use webview-bun, which brings its own copy of the webview library.
- TinyGo cannot load DLLs (`syscall.LoadLibrary` is a todo): OpenGL has a main_tinygo.go using cgo and
  LoadLibrary/GetProcAddress.
