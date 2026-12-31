;; Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. WASM has no float formatter, so the sum is scaled by 1e14,
;; rounded to an i64 and written as integer part, a dot and 14 zero-padded digits.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  ;; output buffer at 64, length kept in $len
  (global $len (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 64) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $invsqr (param $n f64) (result f64)
    (f64.div (f64.const 1) (f64.mul (local.get $n) (local.get $n))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 64))
    (i32.store (i32.const 4) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func (export "_start")
    (local $i i32) (local $sum f64) (local $scaled i64) (local $ip i64) (local $frac i64) (local $k i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $again
        (br_if $done (i32.gt_s (local.get $i) (i32.const 1000)))
        (local.set $sum (f64.add (local.get $sum)
          (call $invsqr (f64.convert_i32_s (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $again)))
    (local.set $scaled (i64.trunc_f64_s
      (f64.add (f64.mul (local.get $sum) (f64.const 1e14)) (f64.const 0.5))))
    (local.set $ip (i64.div_s (local.get $scaled) (i64.const 100000000000000)))
    (local.set $frac (i64.rem_s (local.get $scaled) (i64.const 100000000000000)))
    ;; integer part is a single digit (the sum is below 10)
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (local.get $ip))))
    (call $putc (i32.const 46))
    ;; 14 fraction digits, most significant first
    (local.set $k (i32.const 14))
    (block $fdone
      (loop $fl
        (br_if $fdone (i32.eqz (local.get $k)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (call $putc (i32.add (i32.const 48)
          (i32.wrap_i64 (i64.rem_u
            (i64.div_u (local.get $frac) (call $pow10 (local.get $k)))
            (i64.const 10)))))
        (br $fl)))
    (call $putc (i32.const 10))
    (call $flush))

  ;; 10^k as i64
  (func $pow10 (param $k i32) (result i64)
    (local $r i64)
    (local.set $r (i64.const 1))
    (block $d
      (loop $l
        (br_if $d (i32.eqz (local.get $k)))
        (local.set $r (i64.mul (local.get $r) (i64.const 10)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $l)))
    (local.get $r))
)
