;; Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI gives the program no environment (verify runs wasmtime without --env), so this version checks nothing: it only writes the UTF-8 bytes of U+25B3 (D65: output is deterministic under verify).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; iovec at 0 (pointer, length); bytes written at 8; text at 16: E2 96 B3 0A = U+25B3 and a newline
  (data (i32.const 16) "\e2\96\b3\0a")
  (func $main (export "_start")
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 4))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
