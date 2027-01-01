// SPDX-License-Identifier: MIT
// Per-folder exceptions to scripts/verify.ts, each approved by the owner (cmem/design-decisions.md).
// timeout: seconds per step for that folder (VERIFY_TIMEOUT still overrides it).
// exempt: languages not run for that folder, with the reason; verify reports them as "exempt", which counts as passing.
// noExpected: why the folder has no expected_output.txt; without it such a folder fails as "no-expected" (D29).
// prebuild: commands verify runs once in the example folder before any language (D45), e.g. zig cc building a C
//   library or host from a source file in the folder. "{build}" becomes the folder's build dir. cleanup.ts keeps the source
//   files a prebuild names.
// library: a C source in the folder that verify builds as a shared library once per system the languages run on (D85),
//   into <build dir>/<system>/: <name>.dll on Windows, lib<name>.so elsewhere. Every program gets that system's folder
//   as EXAMPLE_BUILD_DIR (a /mnt/ path in WSL) and the system's name (e.g. mac-arm64) as EXAMPLE_SYSTEM.
// systemLibrary: a C library that must be installed on the system (D98), found with pkg-config. verify links the compiled
//   languages with it; programs that load it at run time get its path as EXAMPLE_LIBRARY.
// webview: the programs use the webview library (D100). verify builds it from ThirdParty/webview for each system and hands it
//   to the languages in the same way as a systemLibrary.
// webviewSource: a C++ source in the folder that becomes part of that library (Objective-C++ on a Mac).
// notOn: languages that cannot run on one system (mac, win or linux), with the reason; verify reports "not-on-<system>",
//   which counts as passing (D85, D100).
// host: a command prefix for each language's last (run) step, e.g. ["{build}/host.exe"] (D37, D45).
// Keys are folder paths relative to the repository, with forward slashes.
export type Exception = {
  timeout?: number; exempt?: Record<string, string>; noExpected?: string; prebuild?: string[][]; host?: string[];
  library?: { source: string; name: string }; // D85
  systemLibrary?: string; // D98
  webview?: boolean; webviewSource?: string; notOn?: Record<string, Record<string, string>>; // D100
  args?: string[]; stdin?: string; // D64: command-line arguments, and a file in the folder fed to stdin
  perLang?: boolean; // D72: each language is compared with expected_output.<lang>.txt (the task's output is language-specific)
  c3Opt?: Record<string, string>; // D90: the C3 optimization level on a system (e.g. mac-arm64) where -O2 does not work
};
const WEBVIEW = { webview: true, notOn: { mac: {
  dart: "a window must run on the program's first thread on a Mac, and Dart runs main() on another one (D100)" } } };
const NO_WINDOW = {
  wasm: "WASI preview 1 has no window or GUI API (D63, D69)",
  grain: "Grain runs on WASI: no window or GUI API (D63, D69)", nu: "Nu has no FFI and no GUI toolkit (D63, D69)",
};
export const EXCEPTIONS: Record<string, Exception> = {
  // D72: tasks whose output is language-specific by nature; each language has its own expected_output.<lang>.txt.
  ...Object.fromEntries(["Reflection_GetSource", "Reflection_ListMethods", "Reflection_ListProperties",
    "VariableSize_Get", "VariableSize_Set", "Metaprogramming", "PragmaticDirectives", "NamingConventions",
    "MemoryLayoutOfADataStructure"].map(t => ["30_ProgrammingLanguageComponents/" + t, { perLang: true }])),
  // D90: built with -O2 on macOS, C3's stack trace ends after its first frame, so nothing is printed.
  "30_ProgrammingLanguageComponents/StackTraces": { perLang: true, c3Opt: { "mac-arm64": "-O1" } },
  // D89: how each language itself divides, rounds and prints.
  ...Object.fromEntries(["no_round", "rounded"].map(t => ["01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/" + t, { perLang: true }])),
  // D67, D100: GUI tasks. WASI has no windows and Nu has no FFI (D63).
  "06_UserInterface/GUIandGraphics/OpenGL": { exempt: { ...NO_WINDOW } },
  "06_UserInterface/GUIandGraphics/_WindowCreation": { exempt: { ...NO_WINDOW }, ...WEBVIEW },
  "06_UserInterface/GUIandGraphics/_Menu_Graphical": { exempt: { ...NO_WINDOW }, ...WEBVIEW },
  "06_UserInterface/GUIandGraphics/_UserInput_Graphical": { exempt: { ...NO_WINDOW }, ...WEBVIEW },
  "06_UserInterface/GUIandGraphics/WindowManagement": { exempt: { ...NO_WINDOW }, webview: true, webviewSource: "window.cc",
    notOn: { ...WEBVIEW.notOn, linux: Object.fromEntries(["swift", "vala", "mojo"].map(l => [l,
      "WSLg's window manager ignores minimize and move requests, so those read-backs cannot match (D69)"])) } },
  // D64: input tasks get their arguments or keyboard input from verify.
  "06_UserInterface/Console/Command-LineArguments": { args: ["-c", "alpha beta", "-h", "gamma"] },
  "06_UserInterface/Console/Menu_text": { stdin: "stdin.txt" },
  "06_UserInterface/Console/UserInput_text": { stdin: "stdin.txt" },
  "30_ProgrammingLanguageComponents/TruthTable": { stdin: "stdin.txt" }, // D75
  "03_FilesAndDataFormats/SimpleDatabase": { args: ["-i"], stdin: "stdin.txt" }, // interactive mode, owner 2026-12-18
  // D20: n = 100..600 is about 1e11 innermost steps. WASM (no threads in WASI preview 1) takes about 143 s;
  // Nu's interpreter would take hours (n = 160 alone takes about 26 s).
  "33_ConcurrencyAndPerformance/SpeedTest/Calc_N": {
    timeout: 300,
    exempt: { nu: "the interpreter cannot finish n = 300..600 in reasonable time (D20)" },
  },
  // D98: GMP, a library for big numbers (macOS: `brew install gmp pkgconf`; Ubuntu: `apt install libgmp-dev pkg-config`).
  "33_ConcurrencyAndPerformance/SpeedTest/PiDigits": { systemLibrary: "gmp" },
  // D22: Nu scores about 12.7 million permutations twice at N = 7 and takes about 6.5 min; the owner chose a longer
  // timeout over an exemption, so Nu is still checked.
  "15_CombinatoricsAndPuzzles/SuperpermutationMinimisation": { timeout: 480 },
  // D25: V (built without -prod) takes about 93 s for about 8.3 million double SHA-256s; the owner chose a longer timeout.
  "21_HashingChecksumsAndValidation/miniMiner": { timeout: 240 },
  // D38: WASI cannot load native libraries; Nu has no FFI.
  // D45, D85: the C library is built once per verify run for each system the languages run on.
  "32_OSSystemAndInterop/CallFunctionFromSharedLibrary": {
    library: { source: "fakeimglib.c", name: "fakeimglib" },
    exempt: {
      wasm: "WASI cannot load a native shared library (D38)",
      grain: "WASI cannot load a native shared library (D38)",
      nu: "Nu has no FFI to load a shared library (D38)",
    },
  },
  // D39: no Win32 calls or child processes under WASI.
  "32_OSSystemAndInterop/WriteToWindowsEventLog": {
    exempt: {
      wasm: "WASI has no Win32 API or child processes (D39)",
      grain: "WASI has no Win32 API or child processes (D39)",
    },
  },
  // D40: WebAssembly cannot execute bytes as code; Nu has no FFI or executable memory.
  "32_OSSystemAndInterop/MachineCode": {
    exempt: {
      wasm: "WebAssembly cannot execute data as machine code (D40)",
      grain: "WebAssembly cannot execute data as machine code (D40)",
      nu: "Nu has no FFI or executable memory (D40)",
    },
  },
  // D37, D45: host.c (the task's C main) is built once; it runs each language's program as the Query process.
  "32_OSSystemAndInterop/UseAnotherLanguageToCallAFunction": {
    prebuild: [["zig", "cc", "-O2", "host.c", "-o", "{build}/host.exe"]],
    host: ["{build}/host.exe"],
  },
};
