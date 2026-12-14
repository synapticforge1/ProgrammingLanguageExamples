;; Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; A Point is two f64 fields in linear memory: x at offset 1024, y at offset 1032.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 bytes written   1024..1039 the Point   2048.. output buffer
  (global $out (mut i32) (i32.const 2048))
  (data (i32.const 1024) "\00\00\00\00\00\00\f0\3f" "\00\00\00\00\00\00\04\40") ;; x = 1.0, y = 2.5
  (data (i32.const 1100) "x=")
  (data (i32.const 1110) ", y=")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (loop $l
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (local.get $n)))))

  ;; print a non-negative f64 below 10 with one decimal place
  (func $put_f1 (param $v f64) (local $t i32)
    (local.set $t (i32.trunc_f64_u (f64.nearest (f64.mul (local.get $v) (f64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $t) (i32.const 10))))
    (call $putc (i32.const 46))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $t) (i32.const 10)))))

  (func (export "_start")
    (call $put_str (i32.const 1100) (i32.const 2))
    (call $put_f1 (f64.load (i32.const 1024)))
    (call $put_str (i32.const 1110) (i32.const 4))
    (call $put_f1 (f64.load (i32.const 1032)))
    (call $putc (i32.const 10))
    (i32.store (i32.const 0) (i32.const 2048))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 2048)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
