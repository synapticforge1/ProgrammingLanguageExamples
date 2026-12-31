;; Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result
  ;;   64.. zero-terminated strings
  ;;   4096.. output buffer (flushed once at the end)
  (data (i32.const 64) "cube\00")
  (data (i32.const 80) "reciprocal\00")
  (data (i32.const 96) "identity\00")
  (data (i32.const 112) "leftRect\00")      ;; rule names, 16 bytes apart
  (data (i32.const 128) "midRect\00")
  (data (i32.const 144) "rightRect\00")
  (data (i32.const 160) "trapezium\00")
  (data (i32.const 176) "simpson\00")
  (data (i32.const 192) " integrated using \00")
  (data (i32.const 224) "\0a  from \00")
  (data (i32.const 240) " to \00")
  (data (i32.const 256) " steps\00")
  (data (i32.const 272) " and fractions\00")
  (data (i32.const 288) ") = \00")

  ;; the integrands (slots 0..2) and the integration methods (slots 3..7)
  (type $math_function (func (param f64) (result f64)))
  (type $integration_method (func (param i32 f64 f64) (result f64)))
  (table funcref (elem $cube $reciprocal $identity $left_rect $mid_rect $right_rect $trapezium $simpson))

  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32)
    (local $c i32)
    (block $end (loop $next
      (br_if $end (i32.eqz (local.tee $c (i32.load8_u (local.get $p)))))
      (call $putc (local.get $c))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; print n with at least $width digits (zero padded)
  (func $put_int (param $n i64) (param $width i32)
    (if (i32.or (i64.ge_u (local.get $n) (i64.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_int (i64.div_u (local.get $n) (i64.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; print x >= 0 with $digits decimals; $scale is 10^digits: round x * scale to a whole number, then place the point
  (func $put_fixed (param $x f64) (param $scale i64) (param $digits i32)
    (local $n i64)
    (local.set $n (i64.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (f64.convert_i64_u (local.get $scale))))))
    (call $put_int (i64.div_u (local.get $n) (local.get $scale)) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_int (i64.rem_u (local.get $n) (local.get $scale)) (local.get $digits)))

  ;; ---- integrands ----
  (func $cube (type $math_function) (param $x f64) (result f64)
    (f64.mul (f64.mul (local.get $x) (local.get $x)) (local.get $x)))
  (func $reciprocal (type $math_function) (param $x f64) (result f64)
    (f64.div (f64.const 1) (local.get $x)))
  (func $identity (type $math_function) (param $x f64) (result f64)
    (local.get $x))

  ;; f(x)
  (func $call_f (param $f i32) (param $x f64) (result f64)
    (call_indirect (type $math_function) (local.get $x) (local.get $f)))

  ;; ---- integration methods ----
  (func $left_rect (type $integration_method) (param $f i32) (param $x f64) (param $h f64) (result f64)
    (call $call_f (local.get $f) (local.get $x)))
  (func $mid_rect (type $integration_method) (param $f i32) (param $x f64) (param $h f64) (result f64)
    (call $call_f (local.get $f) (f64.add (local.get $x) (f64.div (local.get $h) (f64.const 2)))))
  (func $right_rect (type $integration_method) (param $f i32) (param $x f64) (param $h f64) (result f64)
    (call $call_f (local.get $f) (f64.add (local.get $x) (local.get $h))))
  ;; (f(x) + f(x + h)) / 2
  (func $trapezium (type $integration_method) (param $f i32) (param $x f64) (param $h f64) (result f64)
    (f64.div
      (f64.add
        (call $call_f (local.get $f) (local.get $x))
        (call $call_f (local.get $f) (f64.add (local.get $x) (local.get $h))))
      (f64.const 2)))
  ;; (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6
  (func $simpson (type $integration_method) (param $f i32) (param $x f64) (param $h f64) (result f64)
    (f64.div
      (f64.add
        (f64.add
          (call $call_f (local.get $f) (local.get $x))
          (f64.mul (f64.const 4)
            (call $call_f (local.get $f) (f64.add (local.get $x) (f64.div (local.get $h) (f64.const 2))))))
        (call $call_f (local.get $f) (f64.add (local.get $x) (local.get $h))))
      (f64.const 6)))

  ;; h * the sum of meth(f, a + i * h, h) for i in 0..steps-1
  (func $integrate (param $f i32) (param $a f64) (param $b f64) (param $steps i32) (param $meth i32) (result f64)
    (local $h f64) (local $sum f64) (local $i i32)
    (local.set $h (f64.div (f64.sub (local.get $b) (local.get $a)) (f64.convert_i32_s (local.get $steps))))
    (loop $next
      (local.set $sum (f64.add (local.get $sum)
        (call_indirect (type $integration_method)
          (local.get $f)
          (f64.add (local.get $a) (f64.mul (f64.convert_i32_s (local.get $i)) (local.get $h)))
          (local.get $h)
          (local.get $meth))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $steps))))
    (f64.mul (local.get $h) (local.get $sum)))

  ;; all five rules for one integral, first with the note "steps", then with "steps and fractions"
  (func $test (param $name i32) (param $f i32) (param $a f64) (param $b f64) (param $steps i32)
    (local $fractions i32) (local $rule i32)
    (loop $notes
      (local.set $rule (i32.const 0))
      (loop $rules
        (call $put_str (local.get $name))
        (call $put_str (i32.const 192)) ;; " integrated using "
        (call $put_str (i32.add (i32.const 112) (i32.shl (local.get $rule) (i32.const 4))))
        (call $put_str (i32.const 224)) ;; "\n  from "
        (call $put_fixed (local.get $a) (i64.const 10) (i32.const 1))
        (call $put_str (i32.const 240)) ;; " to "
        (call $put_fixed (local.get $b) (i64.const 10) (i32.const 1))
        (call $putc (i32.const 32))
        (call $putc (i32.const 40)) ;; "("
        (call $put_int (i64.extend_i32_u (local.get $steps)) (i32.const 1))
        (call $put_str (i32.const 256)) ;; " steps"
        (if (local.get $fractions) (then (call $put_str (i32.const 272)))) ;; " and fractions"
        (call $put_str (i32.const 288)) ;; ") = "
        (call $put_fixed
          (call $integrate (local.get $f) (local.get $a) (local.get $b) (local.get $steps)
            (i32.add (i32.const 3) (local.get $rule)))
          (i64.const 10000000) (i32.const 7))
        (call $putc (i32.const 10))
        (local.set $rule (i32.add (local.get $rule) (i32.const 1)))
        (br_if $rules (i32.lt_s (local.get $rule) (i32.const 5))))
      (local.set $fractions (i32.add (local.get $fractions) (i32.const 1)))
      (br_if $notes (i32.lt_s (local.get $fractions) (i32.const 2)))))

  (func (export "_start")
    (call $test (i32.const 64) (i32.const 0) (f64.const 0) (f64.const 1) (i32.const 100))
    (call $test (i32.const 80) (i32.const 1) (f64.const 1) (f64.const 100) (i32.const 1000))
    (call $test (i32.const 96) (i32.const 2) (f64.const 0) (f64.const 5000) (i32.const 5000000))
    (call $test (i32.const 96) (i32.const 2) (f64.const 0) (f64.const 6000) (i32.const 6000000))
    (call $flush)))
