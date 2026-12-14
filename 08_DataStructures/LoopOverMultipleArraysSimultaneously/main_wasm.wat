;; Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written,
  ;; 100.. a1 "abc", 110.. a2 "ABC", 120.. a3 {1,2,3} as bytes, 200.. output line
  (data (i32.const 100) "abc")
  (data (i32.const 110) "ABC")
  (data (i32.const 120) "\01\02\03")

  (func (export "_start") (local $i i32) (local $p i32)
    (local.set $i (i32.const 0))
    (local.set $p (i32.const 200))
    (loop $next
      (i32.store8 (local.get $p) (i32.load8_u (i32.add (i32.const 100) (local.get $i))))
      (i32.store8 (i32.add (local.get $p) (i32.const 1)) (i32.load8_u (i32.add (i32.const 110) (local.get $i))))
      (i32.store8 (i32.add (local.get $p) (i32.const 2))
        (i32.add (i32.const 48) (i32.load8_u (i32.add (i32.const 120) (local.get $i)))))
      (i32.store8 (i32.add (local.get $p) (i32.const 3)) (i32.const 10))
      (local.set $p (i32.add (local.get $p) (i32.const 4)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 3))))
    (i32.store (i32.const 0) (i32.const 200))
    (i32.store (i32.const 4) (i32.sub (local.get $p) (i32.const 200)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
