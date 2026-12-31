;; Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
;; Transliterated from main_kt.kt (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. +/- infinity are f64 constants (IEEE 754 is mandatory in WebAssembly).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 64) "true\nfalse\n \n")
  ;; 64..68 "true\n" (5), 69..74 "false\n" (6), 75 " " (1), 76 "\n" (1)

  (func $out (param $off i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $off))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; prints "true" or "false" without a newline
  (func $tf (param $b i32)
    (if (local.get $b)
      (then (call $out (i32.const 64) (i32.const 4)))
      (else (call $out (i32.const 69) (i32.const 5)))))
  (func $nl (call $out (i32.const 76) (i32.const 1)))
  (func $sp (call $out (i32.const 75) (i32.const 1)))

  (func $show (param $x f64)
    ;; isInfinite: |x| == +inf
    (call $tf (f64.eq (f64.abs (local.get $x)) (f64.const inf)))
    (call $nl)
    ;; isFinite: |x| < +inf (false for NaN too)
    (call $tf (f64.lt (f64.abs (local.get $x)) (f64.const inf)))
    (call $nl)
    (call $tf (f64.lt (local.get $x) (f64.const 0)))
    (call $sp)
    (call $tf (f64.gt (local.get $x) (f64.const 0)))
    (call $nl))

  (func (export "_start")
    (call $show (f64.const inf))
    (call $show (f64.const -inf)))
)
