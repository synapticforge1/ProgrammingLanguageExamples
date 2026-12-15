// Per-folder exceptions to scripts/verify.ts, each approved by the owner (cmem/design-decisions.md).
// timeout: seconds per step for that folder (VERIFY_TIMEOUT still overrides it).
// exempt: languages not run for that folder, with the reason; verify reports them as "exempt", which counts as passing.
// noExpected: why the folder has no expected_output.txt; without it such a folder fails as "no-expected" (D29).
// prebuild: commands verify runs once in the example folder before any language (D45), e.g. zig cc building a C
//   library or host from a source file in the folder. "{build}" becomes the folder's build dir. Every program gets
//   EXAMPLE_BUILD_DIR, that dir (a /mnt/ path for Swift and Vala in WSL), to find what was built. cleanup.ts keeps
//   the source files a prebuild names.
// host: a command prefix for each language's last (run) step, e.g. ["{build}/host.exe"] (D37, D45).
// Keys are folder paths relative to the repository, with forward slashes.
export type Exception = {
  timeout?: number; exempt?: Record<string, string>; noExpected?: string; prebuild?: string[][]; host?: string[];
};
export const EXCEPTIONS: Record<string, Exception> = {
  // D20: n = 100..600 is about 1e11 innermost steps. WASM (no threads in WASI preview 1) takes about 143 s;
  // Nu's interpreter would take hours (n = 160 alone takes about 26 s).
  "33_ConcurrencyAndPerformance/_SpeedTest/_Calc_N": {
    timeout: 300,
    exempt: { nu: "the interpreter cannot finish n = 300..600 in reasonable time (D20)" },
  },
  // D22: Nu scores about 12.7 million permutations twice at N = 7 and takes about 6.5 min; the owner chose a longer
  // timeout over an exemption, so Nu is still checked.
  "15_CombinatoricsAndPuzzles/SuperpermutationMinimisation": { timeout: 480 },
  // D25: V (built without -prod) takes about 93 s for about 8.3 million double SHA-256s; the owner chose a longer timeout.
  "21_HashingChecksumsAndValidation/miniMiner": { timeout: 240 },
  // D38: WASI cannot load native libraries; Nu has no FFI.
  // D45: the C library is built once per verify run, as a DLL for Windows and a .so for Swift and Vala in WSL.
  "32_OSSystemAndInterop/CallFunctionFromSharedLibrary": {
    prebuild: [
      ["zig", "cc", "-shared", "-O2", "fakeimglib.c", "-o", "{build}/fakeimglib.dll"],
      ["zig", "cc", "-target", "x86_64-linux-gnu", "-shared", "-fPIC", "-O2", "fakeimglib.c", "-o", "{build}/libfakeimglib.so"],
    ],
    exempt: {
      wasm: "WASI cannot load a native shared library (D38)",
      as: "WASI cannot load a native shared library (D38)",
      grain: "WASI cannot load a native shared library (D38)",
      nu: "Nu has no FFI to load a shared library (D38)",
    },
  },
  // D39: no Win32 calls or child processes under WASI.
  "32_OSSystemAndInterop/WriteToWindowsEventLog": {
    exempt: {
      wasm: "WASI has no Win32 API or child processes (D39)",
      as: "WASI has no Win32 API or child processes (D39)",
      grain: "WASI has no Win32 API or child processes (D39)",
    },
  },
  // D40: WebAssembly cannot execute bytes as code; Nu has no FFI or executable memory.
  "32_OSSystemAndInterop/MachineCode": {
    exempt: {
      wasm: "WebAssembly cannot execute data as machine code (D40)",
      as: "WebAssembly cannot execute data as machine code (D40)",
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
