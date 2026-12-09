// Shared locations for the example scripts. Nothing machine-specific is written here.
// - REPO: the repository root (two levels above this file).
// - WORK: build output and fetched Rosetta Code pages. It is outside the repository and bounded:
//   set PLE_WORK_DIR (a session sets it to its own scratch folder); otherwise <system temp>/ple-work.
//   `bun scripts/clean.ts --all` empties it.
// - LOCAL: cmem/local/, gitignored; verify results and the cleanup log are kept there.
import { join, resolve } from "node:path";
import { tmpdir } from "node:os";

export const REPO = resolve(import.meta.dir, "..", "..");
export const WORK = resolve(process.env.PLE_WORK_DIR ?? join(tmpdir(), "ple-work"));
export const BUILD_ROOT = join(WORK, "build");
export const RC_CODE = join(WORK, "rc_code");
export const LOCAL = join(REPO, "cmem", "local");
export const RESULTS = join(LOCAL, "results");

/** Stable key for an example folder: names its build dir, its WSL binaries and its saved result. */
export const folderKey = (folder: string): string => Bun.hash(resolve(folder)).toString(36);

/** The 18 target languages: key -> canonical file name. */
export const LANG_FILES: Record<string, string> = {
  c: "main_c.c", cpp: "main_cpp.cpp", dart: "main_dart.dart", go: "main_go.go", kt: "main_kt.kt", java: "main_java.java",
  py: "main_py.py", rs: "main_rs.rs", zig: "main_zig.zig", swift: "main_swift.swift", cs: "main_cs.cs", v: "main_v.v",
  ts: "main_ts.ts", js: "main_js.js", wasm: "main_wasm.wat", jl: "main_jl.jl", nu: "main_nu.nu", vala: "main_vala.vala",
};
