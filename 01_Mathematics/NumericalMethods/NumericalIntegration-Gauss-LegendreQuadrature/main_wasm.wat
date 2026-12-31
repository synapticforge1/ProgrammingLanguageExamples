;; Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   lcoef, 10 x 10 f64: row n, column i = coefficient of x^i in the Legendre polynomial of degree n
  ;;   2048..   lroots, 9 f64           2176..  weight, 9 f64
  ;;   4096..   output buffer (flushed once at the end)
  (global $N (mut i32) (i32.const 0))
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; v in decimal, without leading zeros
  (func $put_u64 (param $v i64)
    (if (i64.ge_u (local.get $v) (i64.const 10))
      (then (call $put_u64 (i64.div_u (local.get $v) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  ;; x (10 <= x < 100) with 10 significant digits, so 8 decimals, without trailing zeros
  (func $put_g10 (param $x f64)
    (local $q i64) (local $frac i64) (local $unit i64)
    (local.set $q (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 1e8)))))
    (call $put_u64 (i64.div_u (local.get $q) (i64.const 100000000)))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 100000000)))
    (if (i64.eqz (local.get $frac)) (then (return)))
    (call $putc (i32.const 46))
    ;; one digit at a time from the left, until nothing but zeros is left
    (local.set $unit (i64.const 10000000))
    (loop $digit
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $frac) (local.get $unit)))))
      (local.set $frac (i64.rem_u (local.get $frac) (local.get $unit)))
      (local.set $unit (i64.div_u (local.get $unit) (i64.const 10)))
      (br_if $digit (i64.ne (local.get $frac) (i64.const 0)))))

  ;; ---- cos and exp ----
  ;; Note (WebAssembly): there is no cos or exp instruction, so both are Taylor series here; only 10 digits are printed.
  ;; |x| up to pi
  (func $cos (param $x f64) (result f64)
    (local $t f64) (local $s f64) (local $k f64)
    (local.set $t (f64.const 1))
    (local.set $s (f64.const 1))
    (loop $next
      ;; t = -t * x * x / ((k + 1) (k + 2))
      (local.set $t (f64.neg (f64.div (f64.mul (local.get $t) (f64.mul (local.get $x) (local.get $x)))
        (f64.mul (f64.add (local.get $k) (f64.const 1)) (f64.add (local.get $k) (f64.const 2))))))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $k (f64.add (local.get $k) (f64.const 2)))
      (br_if $next (f64.lt (local.get $k) (f64.const 40))))
    (local.get $s))

  ;; |x| up to 3; exp(-x) = 1 / exp(x) keeps every term positive, so nothing cancels
  (func $exp (param $x f64) (result f64)
    (local $t f64) (local $s f64) (local $k f64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (return (f64.div (f64.const 1) (call $exp (f64.neg (local.get $x)))))))
    (local.set $t (f64.const 1))
    (local.set $s (f64.const 1))
    (loop $next
      (local.set $k (f64.add (local.get $k) (f64.const 1)))
      (local.set $t (f64.div (f64.mul (local.get $t) (local.get $x)) (local.get $k)))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (br_if $next (f64.lt (local.get $k) (f64.const 40))))
    (local.get $s))

  ;; ---- the quadrature ----
  ;; address of lcoef[n][i]
  (func $at (param $n i32) (param $i i32) (result i32)
    (i32.add (i32.const 1024)
      (i32.mul (i32.const 8) (i32.add (i32.mul (local.get $n) (i32.const 10)) (local.get $i)))))

  (func $lege_coef
    (local $n i32) (local $i i32) (local $d f64)
    (f64.store (call $at (i32.const 0) (i32.const 0)) (f64.const 1))
    (f64.store (call $at (i32.const 1) (i32.const 1)) (f64.const 1))
    (local.set $n (i32.const 2))
    (loop $row
      (local.set $d (f64.convert_i32_s (local.get $n)))
      ;; lcoef[n][0] = -(n - 1) * lcoef[n - 2][0] / n
      (f64.store (call $at (local.get $n) (i32.const 0))
        (f64.div
          (f64.mul (f64.sub (f64.const 1) (local.get $d))
            (f64.load (call $at (i32.sub (local.get $n) (i32.const 2)) (i32.const 0))))
          (local.get $d)))
      (local.set $i (i32.const 1))
      (loop $col
        ;; lcoef[n][i] = ((2n - 1) * lcoef[n - 1][i - 1] - (n - 1) * lcoef[n - 2][i]) / n
        (f64.store (call $at (local.get $n) (local.get $i))
          (f64.div
            (f64.sub
              (f64.mul (f64.sub (f64.mul (f64.const 2) (local.get $d)) (f64.const 1))
                (f64.load (call $at (i32.sub (local.get $n) (i32.const 1)) (i32.sub (local.get $i) (i32.const 1)))))
              (f64.mul (f64.sub (local.get $d) (f64.const 1))
                (f64.load (call $at (i32.sub (local.get $n) (i32.const 2)) (local.get $i)))))
            (local.get $d)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $col (i32.le_s (local.get $i) (local.get $n))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $row (i32.le_s (local.get $n) (global.get $N)))))

  (func $lege_eval (param $n i32) (param $x f64) (result f64)
    (local $s f64) (local $i i32)
    (local.set $s (f64.load (call $at (local.get $n) (local.get $n))))
    (local.set $i (local.get $n))
    (loop $next
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (local.set $s (f64.add (f64.mul (local.get $s) (local.get $x)) (f64.load (call $at (local.get $n) (local.get $i)))))
      (br_if $next (local.get $i)))
    (local.get $s))

  ;; n * (x * P_n(x) - P_(n-1)(x)) / (x * x - 1)
  (func $lege_diff (param $n i32) (param $x f64) (result f64)
    (f64.div
      (f64.mul (f64.convert_i32_s (local.get $n))
        (f64.sub
          (f64.mul (local.get $x) (call $lege_eval (local.get $n) (local.get $x)))
          (call $lege_eval (i32.sub (local.get $n) (i32.const 1)) (local.get $x))))
      (f64.sub (f64.mul (local.get $x) (local.get $x)) (f64.const 1))))

  (func $lege_roots
    (local $i i32) (local $x f64) (local $x1 f64)
    (loop $root
      ;; x = cos(pi * (i + 3/4) / (N + 1/2)), i from 0
      (local.set $x (call $cos
        (f64.div
          (f64.mul (f64.const 3.141592653589793) (f64.add (f64.convert_i32_s (local.get $i)) (f64.const 0.75)))
          (f64.add (f64.convert_i32_s (global.get $N)) (f64.const 0.5)))))
      ;; Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
      (loop $newton
        (local.set $x1 (local.get $x))
        (local.set $x (f64.sub (local.get $x)
          (f64.div (call $lege_eval (global.get $N) (local.get $x)) (call $lege_diff (global.get $N) (local.get $x)))))
        (br_if $newton (f64.gt (f64.abs (f64.sub (local.get $x) (local.get $x1))) (f64.const 1e-14))))
      (f64.store (i32.add (i32.const 2048) (i32.mul (local.get $i) (i32.const 8))) (local.get $x))
      ;; weight = 2 / ((1 - x * x) * P'(x)^2)
      (local.set $x1 (call $lege_diff (global.get $N) (local.get $x)))
      (f64.store (i32.add (i32.const 2176) (i32.mul (local.get $i) (i32.const 8)))
        (f64.div (f64.const 2)
          (f64.mul
            (f64.mul (f64.sub (f64.const 1) (f64.mul (local.get $x) (local.get $x))) (local.get $x1))
            (local.get $x1))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $root (i32.lt_s (local.get $i) (global.get $N)))))

  ;; integral of exp over [a, b]
  (func $lege_inte (param $a f64) (param $b f64) (result f64)
    (local $c1 f64) (local $c2 f64) (local $sum f64) (local $i i32)
    (local.set $c1 (f64.div (f64.sub (local.get $b) (local.get $a)) (f64.const 2)))
    (local.set $c2 (f64.div (f64.add (local.get $b) (local.get $a)) (f64.const 2)))
    (loop $next
      (local.set $sum (f64.add (local.get $sum)
        (f64.mul
          (f64.load (i32.add (i32.const 2176) (i32.mul (local.get $i) (i32.const 8))))
          (call $exp (f64.add
            (f64.mul (local.get $c1) (f64.load (i32.add (i32.const 2048) (i32.mul (local.get $i) (i32.const 8)))))
            (local.get $c2))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (global.get $N))))
    (f64.mul (local.get $c1) (local.get $sum)))

  (func (export "_start")
    (global.set $N (i32.const 3))
    (loop $degree
      (call $lege_coef)
      (call $lege_roots)
      (call $put_u64 (i64.extend_i32_s (global.get $N)))
      (call $putc (i32.const 32))
      (call $putc (i32.const 32))
      (call $putc (i32.const 32))
      (call $put_g10 (call $lege_inte (f64.const -3) (f64.const 3)))
      (call $putc (i32.const 10))
      (global.set $N (i32.add (global.get $N) (i32.const 1)))
      (br_if $degree (i32.le_s (global.get $N) (i32.const 9))))
    (call $flush)))
