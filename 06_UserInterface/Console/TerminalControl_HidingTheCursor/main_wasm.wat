;; Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; ESC [ ? 2 5 l LF  ESC [ ? 2 5 h LF  (14 bytes at offset 16)
  (data (i32.const 16) "\1b[?25l\0a\1b[?25h\0a")
  (func (export "_start")
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 14))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
