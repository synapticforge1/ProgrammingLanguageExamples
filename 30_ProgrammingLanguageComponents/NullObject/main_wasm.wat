;; Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no null object; the program checks a reference-free pointer value of 0, as C does.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 8) "x is None\0a")
  (data (i32.const 32) "x is not None\0a")
  (global $object (mut i32) (i32.const 0)) ;; a null pointer is address 0
  (func (export "_start")
    (if (i32.eqz (global.get $object))
      (then
        (i32.store (i32.const 0) (i32.const 8))
        (i32.store (i32.const 4) (i32.const 10)))
      (else
        (i32.store (i32.const 0) (i32.const 32))
        (i32.store (i32.const 4) (i32.const 14))))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 64)))))
