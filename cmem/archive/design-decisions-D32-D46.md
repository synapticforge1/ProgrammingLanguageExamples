# design-decisions D32-D46 (archived)

Moved from design-decisions.md on 2027-01-01 to keep that file under its size limit; newest last.

- **D32 (2026-12-14): MorseCode writes a WAV file.** Sound on a device cannot be verified, and the user's py needs
  sounddevice (not installable by verify). The owner chose, as D16 does for plots: every language prints the message
  and its Morse codes (main_py.py's table, `.` = `.-.-.-`), writes the same `morse.wav` into the folder (1280 Hz, 50 ms
  element, 44100 Hz, 16-bit mono, integer arithmetic) and prints its size and a byte checksum so verify compares it.
  The user's py, rs and ts files change to do the same; nothing plays.
- **D33 (2026-12-14): URL decoding and encoding test the task's cases.** The user's py tested one string. The owner
  chose: URL-Decoding adds the task's `google.com/search?q=%60Abdu%27l-Bah%C3%A1` (UTF-8 out) and `%25%32%35` (one
  pass, gives `%25`); URL-Encoding adds one string with reserved characters, `+` and UTF-8 bytes. The user's py, rs
  and ts files change to print them too.
- **D34 (2026-12-14): Base64 encode data uses a saved favicon.ico.** rosettacode.org answers scripts with 403, so the
  user's live-fetch programs printed only an error. The owner chose the Internet Archive's copy (2015 and 2018 copies
  identical; 3,638 bytes; its base64 matches every excerpt on the RC pages), saved as `favicon.ico` in the folder.
  Every language encodes that file; the user's py, rs and ts keep the live fetch and read the file offline (D8).
- **D35 (2026-12-14): RSA code is rewritten to the task.** The user's py, rs and ts in `20_.../RSA-Encryption` used
  crypto libraries, a random 2048-bit key and OAEP padding (different every run), while the task says "do not call a
  library" and gives a fixed key. The owner chose to rewrite all three to the RC task on its key, each with a
  "Changed (D35)" header line; the library versions stay in git history.
- **D36 (2026-12-14): One-time pad is a fixed demo on the task's pad.** The user's py and ts were interactive menu
  programs with random pads (py also crashed on three options), and rs was empty. The owner chose to rewrite them as a
  fixed demo: the task's Wikipedia example pad (7 lines, first 2 used) is saved in the folder, and every language
  encrypts and decrypts a fixed message with the next unused line and marks it used, working on a temporary copy so
  the saved pad never changes. Each rewritten file has a "Changed (D36)" line; the menu versions stay in git history.
- **D37 (2026-12-14): Use another language to call a function goes through a separate C host.** One C program
  (`host.c`, built with zig cc) calls each language's `Query`, which runs as its own process and returns the result
  over stdin/stdout. The owner chose one method for all 25 languages over in-process linking; headers say so.
- **D38 (2026-12-14): Call a function in a shared library: WASM, Grain and Nu are exempt** (WASI
  cannot load native libraries; Nu has no FFI). The other 21 load a small C library built from the folder.
- **D39 (2026-12-14): Write to Windows event log writes real entries.** 22 languages write one Application-log
  entry per run under a standard source (no administrator rights) and print a fixed confirmation; WASM
  and Grain are exempt (no Win32 or processes under WASI).
- **D40 (2026-12-14): Machine code runs x64 bytes.** 21 languages put x64 bytes that add two ints into executable
  memory and call them (7 + 12 = 19); WASM, Grain and Nu are exempt. If the antivirus blocks
  executable memory, stop and report; never work around it.
- **D41 (2026-12-14): Program termination exits early with status 0.** Each program prints, runs its cleanup
  (exit handler or deferred code) and exits early with 0, so code after the exit never prints; verify is unchanged.
- **D42 (2026-12-15): Executable library is one file per language holding both parts.** Each language allows one
  main_ file, so main_<lang> holds the hailstone "library" functions and the client: it prints the library's own demo
  (27's sequence, the longest under 100,000) and then the most common length under 100,000. main_py keeps importing
  hailstone_lib.py and gains the demo lines; headers explain the single-file form.
- **D43 (2026-12-15): System time prints the time on stderr.** Like D18: each program reads the system time, prints it
  on stderr (verify ignores stderr), and prints a computed check line on stdout.
- **D44 (2026-12-15): Unix ls lists the example folder itself.** main_py lists `.`, sorted by byte order; every
  language does the same. expected_output.txt is written after cleanup and must be updated when the folder's files change.
- **D45 (2026-12-15): verify gets per-folder prebuild and host options.** `scripts/lib/exceptions.ts` can give a
  folder `prebuild` commands (run once before any language; `{build}` is its build dir, which programs get as
  EXAMPLE_BUILD_DIR) and a `host` prefix for each language's run step. CallFunctionFromSharedLibrary builds
  fakeimglib.c as a DLL and a Linux .so (Swift, Vala); UseAnotherLanguageToCallAFunction builds host.c and runs every
  language under it (D37). cleanup.ts keeps the sources a prebuild names.
- **D46 (2026-12-15): WSL interop is on.** Swift and Vala run inside WSL, which could not start Windows programs, so
  they could not write the event log (D39). The owner chose to enable interop in Ubuntu's `/etc/wsl.conf` over
  exempting them; Swift and Vala start powershell.exe through it (machine details in local/environment.md).
