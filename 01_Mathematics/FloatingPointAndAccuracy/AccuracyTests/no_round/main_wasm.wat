;; Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
;; Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
;; Note (WebAssembly): neither WebAssembly nor WASI can turn a float into text, so $put_f64 does it, with 17 significant
;; digits, correctly rounded with whole-number arithmetic only.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec for fd_write, 8..11 bytes-written result, 1024.. output buffer
  (global $out (mut i32) (i32.const 1024))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; n in decimal, with zeros in front up to the given width
  (func $put_digits (param $n i64) (param $width i32)
    (if (i32.or (i64.ge_u (local.get $n) (i64.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_digits (i64.div_u (local.get $n) (i64.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; x with 17 significant digits, for 1/256 <= x < 10^16. The part after the point is kept as a whole number of
  ;; 1/2^60 steps, which holds it exactly; 10 times that number still fits in 64 bits.
  (func $put_f64 (param $x f64)
    (local $digits i64) (local $frac i64) (local $decimals i32) (local $scale i64) (local $i i32)
    (local.set $digits (i64.trunc_f64_u (local.get $x)))
    (local.set $frac (i64.trunc_f64_u (f64.mul
      (f64.sub (local.get $x) (f64.trunc (local.get $x))) (f64.const 0x1p60))))
    ;; move digits from $frac to $digits until there are 17
    (block $enough (loop $next
      (br_if $enough (i64.ge_u (local.get $digits) (i64.const 10000000000000000)))
      (local.set $frac (i64.mul (local.get $frac) (i64.const 10)))
      (local.set $digits (i64.add (i64.mul (local.get $digits) (i64.const 10)) (i64.shr_u (local.get $frac) (i64.const 60))))
      (local.set $frac (i64.and (local.get $frac) (i64.const 0x0fffffffffffffff)))
      (local.set $decimals (i32.add (local.get $decimals) (i32.const 1)))
      (br $next)))
    ;; round on what is left, a half to the even digit
    (if (i64.gt_u (i64.add (local.get $frac) (i64.and (local.get $digits) (i64.const 1))) (i64.const 0x0800000000000000))
      (then (local.set $digits (i64.add (local.get $digits) (i64.const 1)))))
    (if (i64.eq (local.get $digits) (i64.const 100000000000000000)) ;; 9.99... became 10.00...
      (then
        (local.set $digits (i64.const 10000000000000000))
        (local.set $decimals (i32.sub (local.get $decimals) (i32.const 1)))))
    (local.set $scale (i64.const 1))
    (loop $power
      (local.set $scale (i64.mul (local.get $scale) (i64.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $power (i32.lt_s (local.get $i) (local.get $decimals))))
    (call $put_digits (i64.div_u (local.get $digits) (local.get $scale)) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_digits (i64.rem_u (local.get $digits) (local.get $scale)) (local.get $decimals)))

  ;; ---- the test ----
  (func $show (param $first i32) (param $last i32)
    (loop $next
      (call $put_f64 (f64.div (f64.convert_i32_s (local.get $first)) (f64.const 9)))
      (call $putc (i32.const 10))
      (local.set $first (i32.add (local.get $first) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $first) (local.get $last)))))

  (func (export "_start")
    (call $show (i32.const 1) (i32.const 18))
    (call $show (i32.const 56998) (i32.const 57006))
    (call $flush))
)
