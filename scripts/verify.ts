// SPDX-License-Identifier: MIT
// Build and run every main_<lang> file in an example folder; compare stdout with expected_output.txt.
// usage: bun scripts/verify.ts <exampleFolder> [lang ...]
//   langs: c cpp dart go kt java py rs zig swift cs v ts wasm jl nu vala c3 odin d fsx mojo grain tinygo
// usage: bun scripts/verify.ts --run <exampleFolder>/main_<lang>.<ext>
//   builds and runs one program in the same way, shows its output as it comes and compares nothing (for an editor; D97).
//   VERIFY_SHOW=0 prints only the summary line; VERIFY_TIMEOUT=<seconds> per step (default 90).
// Owner-approved per-folder exceptions (a longer timeout, exempt languages, prebuild steps, a host, arguments and
// stdin) are in
// scripts/lib/exceptions.ts.
// Build output goes to <WORK>/build/<folder key>/ (scripts/lib/paths.ts), never into the repository.
// The result is written there as result.json and copied to cmem/local/results/ by scripts/clean.ts.
// Every program runs with the example folder as its working directory and RC_OFFLINE=1 (network examples
// read their saved page). Swift, Vala and Mojo are compiled and run inside WSL (Ubuntu) on Windows, and with the
// machine's own swiftc, valac and pixi elsewhere.
import { existsSync, mkdirSync, readFileSync, writeFileSync, copyFileSync, readdirSync } from "node:fs";
import { join, resolve, basename, dirname, relative } from "node:path";
import { BUILD_ROOT, LANG_FILES, REPO, LDC2, DOTNET, DOTNET_ROOT, folderKey, langFile } from "./lib/paths.ts";
import { EXCEPTIONS } from "./lib/exceptions.ts";

const RUN = process.argv[2] === "--run"; // D97
const target = process.argv[RUN ? 3 : 2];
if (!target) { console.error("usage: bun scripts/verify.ts <exampleFolder> [lang ...]\n       bun scripts/verify.ts --run <file>"); process.exit(2); }
const folder = RUN ? dirname(resolve(target)) : resolve(target);
const only = RUN ? Object.keys(LANG_FILES).filter(l => LANG_FILES[l] === basename(target)) : process.argv.slice(3);
if (RUN && !only.length) { console.error(`${basename(target)} is not the main file of a language: ${Object.values(LANG_FILES).join(" ")}`); process.exit(2); }
const KEY = folderKey(folder);
const BUILD = join(BUILD_ROOT, KEY);
mkdirSync(BUILD, { recursive: true });
const EXC = EXCEPTIONS[relative(REPO, folder).replace(/\\/g, "/")] ?? {};
const fill = (a: string[]) => a.map(s => s.replaceAll("{build}", BUILD));
const TIMEOUT = Number(process.env.VERIFY_TIMEOUT ?? EXC.timeout ?? 90) * 1000;
const isWin = process.platform === "win32";
const exe = (n: string) => join(BUILD, n + (isWin ? ".exe" : ""));
// D85: the system each language runs on, named as in the workspace's platform list (win-x64, mac-arm64, linux-x64, ...).
// On Windows, Swift, Vala and Mojo run in WSL, so theirs is linux-<arch>. Each system has its own folder in the build
// dir; programs get its path as EXAMPLE_BUILD_DIR and its name as EXAMPLE_SYSTEM.
const ARCH: string = process.arch; // x64, arm64 or riscv64
const ZIG_ARCH: Record<string, string> = { x64: "x86_64", arm64: "aarch64", riscv64: "riscv64" };
const HOST_SYSTEM = `${isWin ? "win" : process.platform === "darwin" ? "mac" : "linux"}-${ARCH}`;
const WSL_SYSTEM = `linux-${ARCH}`;
const inWsl = (lang: string) => isWin && ["swift", "vala", "mojo"].includes(lang);
const systemOf = (lang: string) => inWsl(lang) ? WSL_SYSTEM : HOST_SYSTEM;
const systemDir = (system: string) => join(BUILD, system);
// Off x64 a C compiler may fuse a * b + c into one rounding step, which changes last digits; x64 does not by default.
const NO_FMA = ARCH === "x64" ? [] : ["-ffp-contract=off"];
// D95: V and Vala build without optimization unless asked; a speed test asks, or its times say nothing about the language.
const SPEED_TEST = relative(REPO, folder).replace(/\\/g, "/").startsWith("33_ConcurrencyAndPerformance/SpeedTest/");
const V_SPEED = SPEED_TEST ? ["-prod"] : [], VALA_SPEED = SPEED_TEST ? ["-O2"] : [];
// On a Mac, Apple's own compiler: another Swift on PATH (swiftly) may be too old for the system's SDK.
const SWIFTC = process.platform === "darwin" ? "/usr/bin/swiftc" : "swiftc";
const wslPath = (p: string) => "/mnt/" + p[0].toLowerCase() + p.slice(2).replace(/\\/g, "/");

/** D98: a C library installed on this system, found with pkg-config: the linker flags, and the path of its shared library. */
function systemLibrary(name: string) {
  const ask = (...a: string[]) => { try { const r = Bun.spawnSync(["pkg-config", ...a, name]); return r.success ? r.stdout.toString().trim() : ""; } catch { return ""; } };
  const include = ask("--variable=includedir"), dir = ask("--variable=libdir");
  const shared = [dir, isWin ? join(dir, "..", "bin") : dir].filter(Boolean).flatMap(d => readdirSync(d).map(f => join(d, f)))
    .find(f => new RegExp(`^lib${name}(-\\d+)?\\.(so|dylib|dll)$`).test(basename(f)));
  return { compile: include ? ["-I" + include] : [], link: [...(dir ? ["-L" + dir] : []), "-l" + name], dir, shared: shared ?? name };
}
/** D100: the webview library, which verify builds from ThirdParty/webview into the system's build folder. */
const WEBVIEW_SOURCE = join(REPO, "ThirdParty", "webview");
const WEBVIEW_FILE = isWin ? "webview.dll" : process.platform === "darwin" ? "libwebview.dylib" : "libwebview.so";
function webviewLibrary() {
  const dir = systemDir(HOST_SYSTEM);
  return { compile: ["-I" + WEBVIEW_SOURCE], link: ["-L" + dir, "-lwebview"], dir, shared: join(dir, WEBVIEW_FILE) };
}
// Linux: GTK and WebKitGTK must be installed (Ubuntu: apt install libgtk-3-dev libwebkit2gtk-4.1-dev pkg-config).
const GTK = "$(pkg-config --cflags --libs gtk+-3.0 webkit2gtk-4.1)";
const WSL_LIB = () => EXC.webview ? ` -L'${wslPath(systemDir(WSL_SYSTEM))}' -lwebview` : "";
// D101: Dart cannot run on its program's first thread, so its window is in a program of its own, which verify builds as well.
const WEBVIEW_HOST = exe("webview-host");
function webviewSteps(): Step[] {
  const out = join(systemDir(HOST_SYSTEM), WEBVIEW_FILE), source = join(WEBVIEW_SOURCE, "webview.cc");
  const extra = EXC.webviewSource ? [EXC.webviewSource] : [];
  const flags = ["-shared", "-O2", "-std=c++14", "-w", "-DWEBVIEW_BUILD_SHARED"];
  const host = join(WEBVIEW_SOURCE, "host.cc"), actions = extra.length ? ["-DHOST_WINDOW_ACTIONS", "-I" + folder] : [];
  const program = ["-O2", "-std=c++14", "-w", ...actions];
  if (isWin) return [["zig", "c++", ...flags, "-I" + join(WEBVIEW_SOURCE, "webview2"), source, ...extra,
    ...["advapi32", "ole32", "shell32", "shlwapi", "user32", "version"].map(l => "-l" + l), "-o", out],
    ["zig", "c++", ...program, "-DWEBVIEW_SHARED", "-DWEBVIEW_HEADER", host, "-L" + systemDir(HOST_SYSTEM), "-lwebview", "-o", WEBVIEW_HOST],
    ...(systems.has(WSL_SYSTEM) ? [wsl(`c++ ${flags.join(" ")} -fPIC '${wslPath(source)}' ${extra.join(" ")} ${GTK} -ldl -o "$EXAMPLE_LIBRARY"`)] : [])];
  if (process.platform === "darwin") return [["zig", "c++", ...flags, source, ...(extra.length ? ["-x", "objective-c++", ...extra, "-framework", "Cocoa"] : []),
    "-framework", "WebKit", "-install_name", out, "-o", out],
    ["zig", "c++", ...program, "-DWEBVIEW_SHARED", "-DWEBVIEW_HEADER", host, out, "-o", WEBVIEW_HOST]];
  return [["sh", "-c", `c++ ${flags.join(" ")} -fPIC '${source}' ${extra.join(" ")} ${GTK} -ldl -o '${out}' && c++ ${program.join(" ")} -DWEBVIEW_SHARED -DWEBVIEW_HEADER '${host}' '${out}' -lpthread -o '${WEBVIEW_HOST}'`]];
}
const LIB = EXC.systemLibrary ? systemLibrary(EXC.systemLibrary) : EXC.webview ? webviewLibrary() : null;
const LIB_NAME = EXC.systemLibrary ?? "webview";
// D100: a Mac lets only the program's first thread open a window; Java runs main() there only when asked.
const FIRST_THREAD = EXC.webview && process.platform === "darwin" ? ["-XstartOnFirstThread"] : [];
const LIB_FLAGS = LIB ? [...LIB.compile, ...LIB.link] : [];

type Step = string[];
const STEPS: Record<string, (f: string) => Step[]> = {
  // C, C++ and Zig compile and run with `zig run`, which keeps the exe in the Zig cache (ZIG_LOCAL_CACHE_DIR in run(),
  // inside the work dir). This machine's endpoint protection refuses an exe that is replaced or deleted before it has
  // scanned it (2026-12-09), which happened to gcc-built exes. C/C++ use ReleaseFast (like -O2: no UB traps).
  c:     f => [["zig", "run", "-O", "ReleaseFast", "-cflags", "-std=c17", "--", f, "-lc", ...LIB_FLAGS]],
  cpp:   f => [["zig", "run", "-O", "ReleaseFast", "-cflags", "-std=c++23", "--", f, "-lc++", ...LIB_FLAGS]],
  dart:  f => [["dart", "run", f]],
  go:    f => [["go", "run", f]],
  // D85: TinyGo's own macOS library has no dlopen, so in a folder with a C library the Mac's loader resolves it at start.
  tinygo: f => [["tinygo", "build", ...(EXC.library && HOST_SYSTEM.startsWith("mac-") ? ['-ldflags=-extldflags "-undefined dynamic_lookup"'] : []),
                 ...(LIB?.dir ? [`-ldflags=-extldflags "-L${LIB.dir}"`] : []), "-o", exe("tinygo"), f], [exe("tinygo")]],
  kt:    f => [["kotlinc", f, "-include-runtime", "-nowarn", "-d", join(BUILD, "kt.jar")], ["java", ...FIRST_THREAD, "-jar", join(BUILD, "kt.jar")]],
  java:  f => [["java", ...FIRST_THREAD, f]],
  py:    f => [["pixi", "exec", "--spec", "python=3.14", ...pyDeps(f).flatMap(d => ["--spec", d]), "python", f]],
  rs:    f => rustSteps(f),
  zig:   f => [["zig", "run", "-O", "ReleaseSafe", f, ...(LIB ? ["-lc", ...LIB_FLAGS] : [])]],
  swift: f => !isWin ? [[SWIFTC, "-O", f, ...(LIB?.link ?? []), "-o", exe("swift")], [exe("swift")]] :
    [wsl(`. ~/.local/share/swiftly/env.sh && mkdir -p /tmp/vswift && swiftc -O '${wslPath(f)}'${WSL_LIB()} -o /tmp/vswift/${KEY} && /tmp/vswift/${KEY}`)],
  // Build first: on a rebuild `dotnet run` prints compiler warnings to stdout, which would join the compared output.
  // --nologo, not -nologo: with the latter SDK 10.0.101 (macOS) reads the .cs file as an MSBuild project (MSB4025).
  cs:    f => [[DOTNET, "build", "--nologo", "-v", "q", f], [DOTNET, "run", "--no-build", f]],
  v:     f => [["v", ...V_SPEED, ...[...NO_FMA, ...LIB_FLAGS].flatMap(o => ["-cflags", o]), "-o", exe("v"), f], [exe("v")]],
  // D92: Bun runs the TypeScript examples; VERIFY_TS=node checks them in Node (type stripping is its default from 22.18 on).
  ts:    f => [process.env.VERIFY_TS === "node" ? ["node", "--no-warnings", "--experimental-strip-types", f] : ["bun", "run", f]],
  wasm:  f => [["wat2wasm", f, "-o", join(BUILD, "wasm.wasm")], ["wasmtime", "run", "--dir", ".", join(BUILD, "wasm.wasm")]],
  jl:    f => [["julia", "--startup-file=no", f]],
  nu:    f => [["nu", "--no-config-file", f]],
  // D26: C3, Odin and D build to an exe in the build dir that stays until clean.ts (see D15 on the antivirus).
  c3:    f => [["c3c", "-q", "compile-run", EXC.c3Opt?.[HOST_SYSTEM] ?? "-O2", f, ...(LIB ? [...(LIB.dir ? ["-L", LIB.dir] : []), "-l", LIB_NAME] : []), "-o", join(BUILD, "c3")]],
  odin:  f => [["odin", "build", f, "-file", "-o:speed", ...(LIB?.dir ? ["-extra-linker-flags:-L" + LIB.dir] : []), "-out:" + exe("odin")], [exe("odin")]],
  d:     f => [[LDC2, "-O", "-of=" + exe("d"), "-od=" + join(BUILD, "d-obj"), ...(LIB?.link ?? []).map(o => "-L" + o), f], [exe("d")]],
  fsx:   f => [[DOTNET, "fsi", "--quiet", f]],
  // D77: Mojo has no Windows build. Each main_mojo.mojo carries a pixi conda-script block (channels, mojo version,
  // entrypoint), and pixi (in WSL on Windows) builds its environment and runs it.
  mojo:  f => !isWin ? [["pixi", "run", "--quiet", "--experimental", "--script", f]] :
    [wsl(`~/.pixi/bin/pixi run --quiet --experimental --script '${wslPath(f)}'`)],
  // Grain writes .gro files next to the source and a target/ dir in its working directory, so it compiles a copy
  // from inside the build dir (a step starting "@cwd=<dir>" runs there; every other step runs in the example folder).
  grain: f => grainSteps(f),
  vala:  f => !isWin ? [["valac", ...["-lm", ...NO_FMA, ...VALA_SPEED, ...LIB_FLAGS].flatMap(o => ["-X", o]), "-d", BUILD, "-o", "vala", f], [exe("vala")]] :
    [wsl(`E=~/.mamba/envs/vala; export PATH=$E/bin:$PATH PKG_CONFIG_PATH=$E/lib/pkgconfig LD_LIBRARY_PATH=$E/lib:$LD_LIBRARY_PATH; ` +
                   `mkdir -p /tmp/vvala && valac ${["-lm", ...NO_FMA, ...VALA_SPEED].map(o => "-X " + o).join(" ")}${WSL_LIB().replace(/ -/g, " -X -")} -o /tmp/vvala/${KEY} '${wslPath(f)}' 1>&2 && /tmp/vvala/${KEY}`)],
};

function grainSteps(f: string): Step[] {
  const dir = join(BUILD, "grain"); mkdirSync(dir, { recursive: true });
  const src = join(dir, "main_grain.gr"); copyFileSync(f, src);
  return [["@cwd=" + dir, "grain", "compile", "--release", src, "-o", join(dir, "grain.wasm")], ["wasmtime", "run", "--dir", ".", join(dir, "grain.wasm")]];
}

/** A command run by bash inside WSL Ubuntu, in the example folder, with the variables run() sets elsewhere. */
function wsl(cmd: string): Step {
  // D100: where Swift, Vala and Mojo find the webview library that was built for WSL.
  const dir = wslPath(systemDir(WSL_SYSTEM)), lib = EXC.webview ? `export EXAMPLE_LIBRARY='${dir}/libwebview.so' LD_LIBRARY_PATH='${dir}'; ` : "";
  return ["wsl.exe", "-d", "Ubuntu", "-e", "bash", "-lc",
    `export RC_OFFLINE=1 EXAMPLE_BUILD_DIR='${wslPath(systemDir(WSL_SYSTEM))}' EXAMPLE_SYSTEM=${WSL_SYSTEM}; ${lib}cd '${wslPath(folder)}' && ${cmd}`];
}

// Python: PEP 723 inline "dependencies" become pixi --spec entries (conda-forge names usually match PyPI names).
function pyDeps(f: string): string[] {
  const m = readFileSync(f, "utf8").match(/^# \/\/\/ script\s*\n([\s\S]*?)^# \/\/\/\s*$/m);
  if (!m) return [];
  const deps = m[1].split("\n").map(l => l.replace(/^#\s?/, "")).join("\n").match(/dependencies\s*=\s*\[([\s\S]*?)\]/);
  return deps ? [...deps[1].matchAll(/"([^"]+)"/g)].map(x => x[1].replace(/\s+/g, "")) : [];
}

// Rust: a `---` frontmatter (cargo-script) becomes the manifest of a temp Cargo project.
// A leading runner line such as `#!rsxtk csrun` is not part of the program and is skipped.
function rustSteps(f: string): Step[] {
  const src = readFileSync(f, "utf8").replace(/^#![^\n]*\n/, "");
  const fm = src.match(/^---[^\n]*\n([\s\S]*?)\n---\s*\n/);
  const proj = join(BUILD, "rs");
  mkdirSync(join(proj, "src"), { recursive: true });
  let manifest = fm ? fm[1] : "";
  if (!/\[package\]/.test(manifest)) manifest = `[package]\nname = "example"\nversion = "0.1.0"\nedition = "2024"\n\n` + manifest;
  writeFileSync(join(proj, "Cargo.toml"), manifest + "\n\n[workspace]\n");
  writeFileSync(join(proj, "src", "main.rs"), fm ? src.slice(fm[0].length) : src);
  const tgt = join(BUILD, "rs-target");
  return [["cargo", "build", "-q", "--release", "--manifest-path", join(proj, "Cargo.toml"), "--target-dir", tgt],
          [join(tgt, "release", "example" + (isWin ? ".exe" : ""))]];
}

/** End a process and everything it started: `c3c compile-run` and others leave their program running with the pipe open. */
function killTree(pid: number) {
  if (isWin) { Bun.spawnSync(["taskkill", "/PID", String(pid), "/T", "/F"]); return; }
  const kids = Bun.spawnSync(["pgrep", "-P", String(pid)]).stdout.toString().split("\n").filter(Boolean).map(Number);
  try { process.kill(pid, "SIGKILL"); } catch { /* already gone */ }
  kids.forEach(killTree);
}

/** live: the program uses this terminal itself, and has no time limit. */
async function run(step: Step, input?: string, live = false) {
  const cwd = step[0].startsWith("@cwd=") ? step[0].slice(5) : folder;
  const cmd = step[0].startsWith("@cwd=") ? step.slice(1) : step;
  const env = { ...process.env, NO_COLOR: "1", RC_OFFLINE: "1", DOTNET_CLI_TELEMETRY_OPTOUT: "1", DOTNET_NOLOGO: "1",
    ZIG_LOCAL_CACHE_DIR: join(BUILD, "zig-cache"),
    EXAMPLE_BUILD_DIR: systemDir(HOST_SYSTEM), EXAMPLE_SYSTEM: HOST_SYSTEM,
    // D98: cgo and rustc take the flags from here; programs that load the library at run time get its path.
    ...(LIB && { EXAMPLE_LIBRARY: LIB.shared, CGO_CFLAGS: LIB.compile.join(" "), CGO_LDFLAGS: LIB.link.join(" "),
      ...(LIB.dir && { RUSTFLAGS: "-L native=" + LIB.dir }) }),
    // D100: the linked programs look for the library that verify built in these places.
    ...(EXC.webview && { EXAMPLE_WEBVIEW_HOST: WEBVIEW_HOST }),
    ...(EXC.webview && (isWin ? { PATH: LIB!.dir + ";" + process.env.PATH } : { LD_LIBRARY_PATH: LIB!.dir })) } as Record<string, string | undefined>;
  if (cmd.includes(DOTNET)) { // use this SDK, not one another install points the user variables at (D28, D30)
    // DOTNET_CLI_UI_LANGUAGE (VS Code sets it) makes `dotnet fsi` add --preferreduilang to the script's arguments.
    for (const k of Object.keys(env)) if (/^(msbuildsdkspath|dotnet_root|dotnet_cli_ui_language)$/i.test(k)) delete env[k];
    if (DOTNET_ROOT) env.DOTNET_ROOT = DOTNET_ROOT;
  }
  if (live) return { code: await Bun.spawn(cmd, { cwd, stdio: ["inherit", "inherit", "inherit"], env }).exited, out: "", err: "", timedOut: false };
  const p = Bun.spawn(cmd, { cwd, stdin: input ? Bun.file(input) : "ignore", stdout: "pipe", stderr: "pipe", env });
  let timedOut = false; // a crash also ends with a signal, so only the timer decides
  const timer = setTimeout(() => { timedOut = true; killTree(p.pid); }, TIMEOUT);
  const [out, err] = await Promise.all([new Response(p.stdout).text(), new Response(p.stderr).text()]);
  const code = await p.exited; clearTimeout(timer);
  return { code, out, err: p.signalCode && !timedOut ? `${err}\nended by ${p.signalCode}` : err, timedOut };
}

const results: Record<string, { status: string; output?: string; error?: string }> = {};
const norm = (t: string) => t.replace(/\r\n/g, "\n").split("\n").map(l => l.trimEnd()).join("\n").trim();
const expFile = join(folder, "expected_output.txt");
const shared = existsSync(expFile) ? norm(readFileSync(expFile, "utf8")) : null;
// D72: a perLang folder compares each language with its own expected_output.<lang>.txt, or with
// expected_output.<lang>.<system>.txt where one system's result really differs (D89).
const expectedFor = (lang: string) => {
  // TinyGo builds main_go.go (D27), so it falls back to the Go file.
  const own = join(folder, `expected_output.${lang}.txt`), go = join(folder, "expected_output.go.txt");
  const bySystem = (p: string) => p.replace(/\.txt$/, `.${systemOf(lang)}.txt`);
  const f = [bySystem(own), own, ...(lang === "tinygo" ? [bySystem(go), go] : [])].find(p => existsSync(p)) ?? own;
  return EXC.perLang ? (existsSync(f) ? norm(readFileSync(f, "utf8")) : null) : shared;
};
const folderFiles = new Set(readdirSync(folder));
// D85: the systems this run's languages use, each with its folder in the build dir.
const systems = new Set(Object.keys(LANG_FILES).filter(l => only.length ? only.includes(l) : langFile(folderFiles, l) && !EXC.exempt?.[l]).map(systemOf));
systems.add(HOST_SYSTEM);
for (const s of systems) mkdirSync(systemDir(s), { recursive: true });
/** Build the folder's C library for one system: <name>.dll on Windows, lib<name>.so elsewhere (dlopen on a Mac takes .so too). */
function libraryStep(lib: { source: string; name: string }, system: string): Step {
  const out = join(systemDir(system), system.startsWith("win-") ? lib.name + ".dll" : `lib${lib.name}.so`);
  const cross = system === HOST_SYSTEM ? [] : ["-target", (ZIG_ARCH[ARCH] ?? ARCH) + "-linux-gnu"];
  return ["zig", "cc", ...cross, "-shared", ...(system.startsWith("win-") ? [] : ["-fPIC"]), "-O2", lib.source, "-o", out];
}
// D45: build what the folder's programs need (a C library, a host) before any language runs.
for (const step of [...(EXC.prebuild ?? []).map(fill), ...(EXC.library ? [...systems].map(s => libraryStep(EXC.library!, s)) : []), ...(EXC.webview ? webviewSteps() : [])]) {
  const r = await run(step);
  if (r.code !== 0) { console.error(`prebuild failed: ${step.join(" ")}\n${r.out}${r.err}`); process.exit(1); }
}
for (const lang of Object.keys(LANG_FILES)) {
  if (only.length && !only.includes(lang)) continue;
  const file = langFile(folderFiles, lang);
  if (!file) { results[lang] = { status: "missing" }; continue; }
  const f = join(folder, file);
  if (EXC.exempt?.[lang] && !only.includes(lang)) { results[lang] = { status: "exempt", output: EXC.exempt[lang] }; continue; }
  const notHere = EXC.notOn?.[systemOf(lang).split("-")[0]]?.[lang];
  if (notHere && !only.includes(lang)) { results[lang] = { status: "not-on-" + systemOf(lang), output: notHere }; continue; }
  let last: Awaited<ReturnType<typeof run>> | undefined, failed = false;
  const steps = STEPS[lang](f);
  // D37/D45: a host runs the program; it wraps the last (run) step. A "@cwd=" marker stays first.
  if (EXC.host) {
    const s = steps[steps.length - 1], cwd = s[0].startsWith("@cwd=") ? [s[0]] : [];
    steps[steps.length - 1] = [...cwd, ...fill(EXC.host), ...s.slice(cwd.length)];
  }
  // D64: arguments go on the run (last) step; these toolchains need "--" before them. In WSL (Windows) they join the bash line.
  if (EXC.args) {
    const s = steps[steps.length - 1];
    // Mojo: pixi run --script would read flags like -c as its own; "--" hands the rest to the script.
    if (inWsl(lang)) s[s.length - 1] += (lang === "mojo" ? " --" : "") + " " + EXC.args.map(a => "'" + a.replace(/'/g, "'\\''") + "'").join(" ");
    else s.push(...(["c", "cpp", "zig", "cs", "c3", "fsx", "nu", "mojo"].includes(lang) ? ["--"] : []), ...EXC.args);
  }
  if (RUN) {
    for (const step of steps.slice(0, -1)) {
      const r = await run(step);
      if (r.code !== 0) { console.error(r.out + r.err); process.exit(1); }
    }
    process.exit((await run(steps[steps.length - 1], undefined, true)).code);
  }
  for (const [i, step] of steps.entries()) {
    last = await run(step, EXC.stdin && i === steps.length - 1 ? join(folder, EXC.stdin) : undefined);
    if (last.code !== 0) { failed = true; break; }
  }
  const out = last!.out;
  results[lang] = failed
    ? { status: last!.timedOut ? "timeout" : "fail", output: out.slice(-1500), error: last!.err.slice(-2500) }
    // A folder without expected_output.txt fails unless exceptions.ts says otherwise (D29).
    : { status: expectedFor(lang) === null ? (EXC.noExpected ? "pass" : "no-expected") : norm(out) === expectedFor(lang) ? "pass" : "MISMATCH",
        output: out.length > 4000 ? out.slice(0, 4000) + "\n...[truncated]" : out };
}
console.log(`${basename(folder)} [${[...systems].join(", ")}] => ${Object.entries(results).map(([l, r]) => `${l}:${r.status}`).join(" ")}`);
writeFileSync(join(BUILD, "result.json"), JSON.stringify({ folder: basename(folder), system: HOST_SYSTEM, results }, null, 2));
if (process.env.VERIFY_SHOW !== "0")
  for (const [l, r] of Object.entries(results)) if (r.status !== "missing")
    console.log(`\n----- ${l} [${r.status}] -----\n${(r.output ?? "").trimEnd()}${r.error ? "\n[stderr]\n" + r.error.trimEnd() : ""}`);
const bad = Object.values(results).filter(r => !["pass", "missing", "exempt"].includes(r.status) && !r.status.startsWith("not-on-")).length;
process.exit(bad ? 1 : 0);
