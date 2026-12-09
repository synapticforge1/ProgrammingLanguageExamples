;; Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no assert instruction: a failed check executes `unreachable`, which traps and stops the program.
;; WebAssembly text format using WASI for output. Run: wat2wasm main_wasm.wat -o main.wasm && wasmtime run main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..7 iovec   8..11 bytes written   16.. "Assertion passed: the value is 42\n" (34 bytes)
  (data (i32.const 16) "Assertion passed: the value is 42\n")

  (func $main (export "_start")
    (local $x i32)
    (local.set $x (i32.const 42))
    ;; assert x == 42
    (if (i32.ne (local.get $x) (i32.const 42))
      (then (unreachable)))
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 34))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
