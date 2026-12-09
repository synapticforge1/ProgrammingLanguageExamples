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
| kt | Kotlin 2.5 | `kotlinc -include-runtime`, then `java -jar` (about 10 s; verify it near the end) |
| java | Java 25 | `java main_java.java` (single-file launch) |
| py | Python 3.14 | `pixi exec --spec python=3.14 [--spec <dep>] python`; PEP 723 deps become `--spec` |
| rs | Rust nightly 1.101 | a temp Cargo project; frontmatter `[dependencies]` becomes its manifest |
| zig | Zig 0.17 | `zig run -O ReleaseSafe main_zig.zig` |
| swift | Swift 6.4 | `swiftc -O` inside WSL Ubuntu (swiftly) |
| cs | .NET 11 | `dotnet11 build main_cs.cs`, then `dotnet11 run --no-build main_cs.cs` (file-based app) |
| v | V 0.5.2 | `v -o` |
| ts | Deno 2.9 | `deno run -A` |
| js | Bun | `bun` |
| wasm | wabt + wasmtime | `wat2wasm`, then `wasmtime run --dir .` (WASI preview 1) |
| jl | Julia 1.13 | `julia --startup-file=no` |
| nu | Nu 0.117 | `nu --no-config-file` |
| vala | Vala 0.56 | `valac` inside WSL Ubuntu, from a micromamba environment |

## Language notes

- C, C++ and Zig run through `zig run` (D15, 2026-12-09): all 50 complete folders passed. C and C++ use ReleaseFast
  (like -O2); ReleaseSafe would add undefined-behaviour traps that gcc builds never had.

- Java: `public class Main` with `public static void main(String[] args)`.
- Python, Julia, Dart, TypeScript: standard library only in new files (`using Printf` is fine in Julia).
- Rust: a plain `fn main` file; external crates only through the cargo-script frontmatter.
- C#: top-level statements; a `static` local function declared before use is fine. First build takes 10-20 s. A rebuild prints warnings to stdout, so verify builds first.
- `dotnet10` hangs on `run` and `build` here (its MSBuild loads SDK 11 tasks); use `dotnet11`. Plain `dotnet` has no SDK.
- V: `fn main()`; `arr.map(it.str()).join(' ')`.
- Nu: top-level statements; `mut` variables change inside `while`/`for` but not inside closures (`each {}`);
  `a..<b` counts downward when b < a; print with `print`.
- Vala: GLib only (no libgee in conda-forge); `void main()`, `print("%s\n", ...)`.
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
