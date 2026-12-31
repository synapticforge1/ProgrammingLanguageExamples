;; Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The printer rounds to 14 significant digits (D74, f64.nearest rounds an exact tie to the even digit): it scales the value
;; by a power of ten (exact up to 1e22), writes the 14 digits and places the point, or an exponent below 0.0001.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   100.. text pieces
  ;;   3000..3013 digit scratch   4096.. output buffer (flushed once at the end)
  (data (i32.const 100) "Equation(X1,2 = X1 = , X2 =  + ")
  ;; "Equation(" 100 9   "X1,2 = " 109 7   "X1 = " 116 5   ", X2 = " 121 7   " + " 128 3   ", " 121 2
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (local $i i32)
    (loop $next
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $len)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; write the 14 decimal digits of v (zero padded) into the scratch at 3000
  (func $fill14 (param $v i64)
    (local $i i32)
    (local.set $i (i32.const 13))
    (loop $d
      (i32.store8 (i32.add (i32.const 3000) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $d (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; print x rounded to 14 significant digits, written like Python's repr: ".0" on a whole number, d.ddde-XX below 0.0001
  ;; (for x = 0 and 1e-9 <= |x| < 1e14)
  (func $num (param $x f64)
    (local $a f64) (local $s f64) (local $n f64) (local $exp i32) (local $lead i32) (local $end i32) (local $z i32)
    (if (f64.eq (local.get $x) (f64.const 0))
      (then
        (call $putc (i32.const 48)) (call $putc (i32.const 46)) (call $putc (i32.const 48))
        (return)))
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $s (f64.const 1))
    ;; scale so that a * s has 14 digits before the point; the value is d.ddd * 10^exp
    (local.set $exp (i32.const 13))
    (block $b1 (loop $l1
      (br_if $b1 (f64.ge (f64.mul (local.get $a) (local.get $s)) (f64.const 1e13)))
      (local.set $s (f64.mul (local.get $s) (f64.const 10)))
      (local.set $exp (i32.sub (local.get $exp) (i32.const 1)))
      (br $l1)))
    (local.set $n (f64.nearest (f64.mul (local.get $a) (local.get $s))))
    ;; rounding up can give a 15th digit
    (if (f64.ge (local.get $n) (f64.const 1e14))
      (then
        (local.set $n (f64.const 1e13))
        (local.set $exp (i32.add (local.get $exp) (i32.const 1)))))
    (call $fill14 (i64.trunc_f64_s (local.get $n)))
    ;; end = number of digits left without the trailing zeros
    (local.set $end (i32.const 14))
    (loop $l3
      (if (i32.eq (i32.load8_u (i32.add (i32.const 2999) (local.get $end))) (i32.const 48))
        (then
          (local.set $end (i32.sub (local.get $end) (i32.const 1)))
          (br $l3))))
    (if (i32.lt_s (local.get $exp) (i32.const -4))
      (then
        (call $putc (i32.load8_u (i32.const 3000)))
        (if (i32.gt_s (local.get $end) (i32.const 1))
          (then
            (call $putc (i32.const 46))
            (call $puts (i32.const 3001) (i32.sub (local.get $end) (i32.const 1)))))
        (call $putc (i32.const 101)) ;; e
        (call $putc (i32.const 45))
        (local.set $z (i32.sub (i32.const 0) (local.get $exp)))
        (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $z) (i32.const 10))))
        (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $z) (i32.const 10))))
        (return)))
    (if (i32.lt_s (local.get $exp) (i32.const 0))
      (then
        ;; 0.000ddd
        (call $putc (i32.const 48))
        (call $putc (i32.const 46))
        (local.set $z (i32.sub (i32.const -1) (local.get $exp)))
        (block $b4 (loop $l4
          (br_if $b4 (i32.le_s (local.get $z) (i32.const 0)))
          (call $putc (i32.const 48))
          (local.set $z (i32.sub (local.get $z) (i32.const 1)))
          (br $l4)))
        (call $puts (i32.const 3000) (local.get $end)))
      (else
        ;; lead = digits before the point
        (local.set $lead (i32.add (local.get $exp) (i32.const 1)))
        (call $puts (i32.const 3000) (local.get $lead))
        (call $putc (i32.const 46))
        (if (i32.gt_s (local.get $end) (local.get $lead))
          (then (call $puts (i32.add (i32.const 3000) (local.get $lead)) (i32.sub (local.get $end) (local.get $lead))))
          (else (call $putc (i32.const 48)))))))

  ;; print the complex number r + i*i
  (func $put_complex (param $r f64) (param $i f64)
    (if (f64.eq (local.get $i) (f64.const 0))
      (then (call $num (local.get $r)) (return)))
    (if (f64.ne (local.get $r) (f64.const 0))
      (then
        (call $num (local.get $r))
        (call $puts (i32.const 128) (i32.const 3))))
    (call $num (local.get $i))
    (call $putc (i32.const 105)))

  ;; print an equation and its two roots
  (func $solve (param $a f64) (param $b f64) (param $c f64)
    (local $a2 f64) (local $d f64) (local $r f64) (local $i f64) (local $r2 f64)
    (call $puts (i32.const 100) (i32.const 9))
    (call $num (local.get $a))
    (call $puts (i32.const 121) (i32.const 2))
    (call $num (local.get $b))
    (call $puts (i32.const 121) (i32.const 2))
    (call $num (local.get $c))
    (call $putc (i32.const 41))
    (call $putc (i32.const 10))

    (local.set $a2 (f64.add (local.get $a) (local.get $a)))
    ;; discriminant
    (local.set $d (f64.sub (f64.mul (local.get $b) (local.get $b))
      (f64.mul (f64.mul (f64.const 4) (local.get $a)) (local.get $c))))
    (if (f64.lt (local.get $d) (f64.const 0))
      (then
        (local.set $r (f64.div (f64.neg (local.get $b)) (local.get $a2)))
        (local.set $i (f64.div (f64.sqrt (f64.neg (local.get $d))) (local.get $a2)))
        (call $puts (i32.const 116) (i32.const 5))
        (call $put_complex (local.get $r) (local.get $i))
        (call $puts (i32.const 121) (i32.const 7))
        (call $put_complex (local.get $r) (f64.neg (local.get $i))))
      (else
        ;; avoid calculating -b +/- sqrt(d), to avoid any
        ;; subtractive cancellation when it is near zero.
        (local.set $r (f64.div
          (if (result f64) (f64.lt (local.get $b) (f64.const 0))
            (then (f64.add (f64.neg (local.get $b)) (f64.sqrt (local.get $d))))
            (else (f64.sub (f64.neg (local.get $b)) (f64.sqrt (local.get $d)))))
          (local.get $a2)))
        (local.set $r2 (f64.div (local.get $c) (f64.mul (local.get $a) (local.get $r))))
        (if (f64.eq (local.get $r) (local.get $r2))
          (then
            (call $puts (i32.const 109) (i32.const 7))
            (call $num (local.get $r)))
          (else
            (call $puts (i32.const 116) (i32.const 5))
            (call $num (local.get $r))
            (call $puts (i32.const 121) (i32.const 7))
            (call $num (local.get $r2))))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $solve (f64.const 1) (f64.const 22) (f64.const -1323)) ;; two distinct real roots
    (call $solve (f64.const 6) (f64.const -23) (f64.const 20))   ;; with a != 1
    (call $solve (f64.const 1) (f64.const -1e9) (f64.const 1))   ;; with one root near zero
    (call $solve (f64.const 1) (f64.const 2) (f64.const 1))      ;; one real root (double root)
    (call $solve (f64.const 1) (f64.const 0) (f64.const 1))      ;; two imaginary roots
    (call $solve (f64.const 1) (f64.const 1) (f64.const 1))      ;; two complex roots
    (call $flush)))
