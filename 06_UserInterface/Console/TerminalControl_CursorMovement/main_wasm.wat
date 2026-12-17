;; Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; the whole sequence, 49 bytes at offset 16 (ESC = \1b), fallback screen 80 x 24 (D65):
  ;; clear, move to 10;10, left, right, up, down, line start, line end (col 80), top left, bottom right (24;80), LF
  (data (i32.const 16) "\1b[2J\1b[10;10H\1b[1D\1b[1C\1b[1A\1b[1B\1b[1G\1b[80G\1b[H\1b[24;80H\0a")
  (func (export "_start")
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 49))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
