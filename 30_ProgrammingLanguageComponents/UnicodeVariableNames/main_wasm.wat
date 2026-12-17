;; Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text-format identifiers ($name) are ASCII only, so this program names the variable $Delta instead of Δ.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; "2\n" is built at address 16; the iovec is at 0..7, bytes written at 8
  (func (export "_start") (local $Delta i32)
    (local.set $Delta (i32.const 1))
    (local.set $Delta (i32.add (local.get $Delta) (i32.const 1)))
    (i32.store8 (i32.const 16) (i32.add (i32.const 48) (local.get $Delta)))
    (i32.store8 (i32.const 17) (i32.const 10))
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 2))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
