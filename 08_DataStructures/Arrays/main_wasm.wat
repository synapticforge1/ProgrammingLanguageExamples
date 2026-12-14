;; Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the i32 array (room for 2 elements)
  ;;   4096..   output buffer
  (global $arr i32 (i32.const 1024))

  (func (export "_start")
    (local $n i32)
    ;; "append" two values to the array, then assign array[0] = 2
    (i32.store (global.get $arr) (i32.const 1))
    (i32.store (i32.add (global.get $arr) (i32.const 4)) (i32.const 3))
    (i32.store (global.get $arr) (i32.const 2))
    ;; print array[0] as one digit followed by a newline
    (i32.store8 (i32.const 4096)
      (i32.add (i32.const 48) (i32.load (global.get $arr))))
    (i32.store8 (i32.const 4097) (i32.const 10))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.const 2))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
