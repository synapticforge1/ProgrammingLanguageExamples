;; Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; UTF-8 bytes of the pound sign (C2 A3) and a newline
  (data (i32.const 8) "\c2\a3\0a")
  (func (export "_start")
    (i32.store (i32.const 0) (i32.const 8))   ;; iov.buf
    (i32.store (i32.const 4) (i32.const 3))   ;; iov.len
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 24)))))
