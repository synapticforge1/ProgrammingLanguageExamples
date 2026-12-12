// Shared locations for the example scripts. Nothing machine-specific is written here.
// - REPO: the repository root (two levels above this file).
// - WORK: build output and fetched Rosetta Code pages. It is outside the repository and bounded:
//   set PLE_WORK_DIR (a session sets it to its own scratch folder); otherwise <system temp>/ple-work.
//   `bun scripts/clean.ts --all` empties it.
// - LOCAL: cmem/local/, gitignored; verify results and the cleanup log are kept there.
import { join, resolve } from "node:path";
import { tmpdir, homedir } from "node:os";
import { existsSync } from "node:fs";

export const REPO = resolve(import.meta.dir, "..", "..");
export const WORK = resolve(process.env.PLE_WORK_DIR ?? join(tmpdir(), "ple-work"));
export const BUILD_ROOT = join(WORK, "build");
export const RC_CODE = join(WORK, "rc_code");
export const LOCAL = join(REPO, "cmem", "local");
export const RESULTS = join(LOCAL, "results");

/** Stable key for an example folder: names its build dir, its WSL binaries and its saved result. */
export const folderKey = (folder: string): string => Bun.hash(resolve(folder)).toString(36);

/** The 25 target languages: key -> canonical file name (C3, Odin, D, F# script, AssemblyScript and Grain added 2026-12-09, D26;
 *  TinyGo added 2026-12-09, D27). */
export const LANG_FILES: Record<string, string> = {
  c: "main_c.c", cpp: "main_cpp.cpp", dart: "main_dart.dart", go: "main_go.go", kt: "main_kt.kt", java: "main_java.java",
  py: "main_py.py", rs: "main_rs.rs", zig: "main_zig.zig", swift: "main_swift.swift", cs: "main_cs.cs", v: "main_v.v",
  ts: "main_ts.ts", js: "main_js.js", wasm: "main_wasm.wat", jl: "main_jl.jl", nu: "main_nu.nu", vala: "main_vala.vala",
  c3: "main_c3.c3", odin: "main_odin.odin", d: "main_d.d", fsx: "main_fsx.fsx", as: "main_as.ts", grain: "main_grain.gr",
  tinygo: "main_tinygo.go",
};

/** A language whose own file is optional: without it, the named file is used. TinyGo builds main_go.go unless a
 *  folder needs a TinyGo-specific main_tinygo.go (D27). */
export const LANG_FALLBACK: Record<string, string> = { tinygo: LANG_FILES.go };

/** The file a folder uses for a language, given the folder's file names; null if it has none. */
export function langFile(files: Set<string>, lang: string): string | null {
  if (files.has(LANG_FILES[lang])) return LANG_FILES[lang];
  const fb = LANG_FALLBACK[lang];
  return fb && files.has(fb) ? fb : null;
}

// Tools that are not on PATH. LDC (D) comes from scoop without a shim; AssemblyScript (asc and its WASI shim) is
// installed with bun into a tools folder outside the repository. Both can be overridden by environment variables.
const LDC_SCOOP = join(homedir(), "scoop", "apps", "ldc", "current", "bin", "ldc2.exe");
export const LDC2 = process.env.PLE_LDC2 ?? (existsSync(LDC_SCOOP) ? LDC_SCOOP : "ldc2");
export const AS_DIR = process.env.PLE_AS_DIR ?? join(homedir(), ".ple-tools", "assemblyscript");
// The .NET SDK for C# and F#: .NET 10 LTS from scoop's dotnet-sdk-lts (D30; .NET 11 until it was removed 2026-12-11).
// verify runs its dotnet.exe directly and sets DOTNET_ROOT to it, clearing MSBuildSDKsPath, so no other install's user
// variables can redirect the build (D28). PLE_DOTNET_ROOT overrides the folder.
const DOTNET_SCOOP = join(homedir(), "scoop", "apps", "dotnet-sdk-lts", "current");
export const DOTNET_ROOT = process.env.PLE_DOTNET_ROOT ?? (existsSync(DOTNET_SCOOP) ? DOTNET_SCOOP : undefined);
export const DOTNET = DOTNET_ROOT ? join(DOTNET_ROOT, process.platform === "win32" ? "dotnet.exe" : "dotnet") : "dotnet";
