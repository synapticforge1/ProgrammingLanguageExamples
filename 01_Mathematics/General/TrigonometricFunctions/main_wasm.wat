;; Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no sin, cos, tan, asin, acos or atan, so they are written here in plain double arithmetic (Taylor series for sin and cos,
;; tan = sin / cos, Newton's method for the inverses): good to about 1e-15, which is enough because each value is printed
;; rounded to 14 significant digits (D74), an exact tie to the even digit, without trailing zeros (so 1.0 prints as 1).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     the labels below        4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "Sine: ")
  (data (i32.const 80) "Cosine: ")
  (data (i32.const 96) "Tangent: ")
  (data (i32.const 112) "Arcsine: ")
  (data (i32.const 128) "Arccosine: ")
  (data (i32.const 144) "Arctangent: ")
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (loop $copy
      (if (i32.lt_s (local.get $i) (local.get $n))
        (then
          (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $copy)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- sin and cos by Taylor series (|x| up to about 2) ----
  (func $sin (param $x f64) (result f64)
    (local $t f64) (local $s f64) (local $i i32) (local $n f64)
    (local.set $t (local.get $x))
    (local.set $s (local.get $x))
    (local.set $i (i32.const 1))
    (loop $next
      (local.set $n (f64.convert_i32_s (i32.mul (i32.const 2) (local.get $i))))
      ;; t = -t * x * x / (2i (2i + 1))
      (local.set $t (f64.neg (f64.div (f64.mul (local.get $t) (f64.mul (local.get $x) (local.get $x)))
        (f64.mul (local.get $n) (f64.add (local.get $n) (f64.const 1))))))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $i) (i32.const 20))))
    (local.get $s))

  (func $cos (param $x f64) (result f64)
    (local $t f64) (local $s f64) (local $i i32) (local $n f64)
    (local.set $t (f64.const 1))
    (local.set $s (f64.const 1))
    (local.set $i (i32.const 1))
    (loop $next
      (local.set $n (f64.convert_i32_s (i32.mul (i32.const 2) (local.get $i))))
      ;; t = -t * x * x / ((2i - 1) 2i)
      (local.set $t (f64.neg (f64.div (f64.mul (local.get $t) (f64.mul (local.get $x) (local.get $x)))
        (f64.mul (f64.sub (local.get $n) (f64.const 1)) (local.get $n)))))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $i) (i32.const 20))))
    (local.get $s))

  (func $tan (param $x f64) (result f64)
    (f64.div (call $sin (local.get $x)) (call $cos (local.get $x))))

  ;; asin by Newton's method on sin(g) - y = 0
  (func $asin (param $y f64) (result f64)
    (local $g f64) (local $i i32)
    (local.set $g (f64.add (local.get $y)
      (f64.div (f64.mul (local.get $y) (f64.mul (local.get $y) (local.get $y))) (f64.const 6))))
    (loop $next
      (local.set $g (f64.sub (local.get $g)
        (f64.div (f64.sub (call $sin (local.get $g)) (local.get $y)) (call $cos (local.get $g)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 8))))
    (local.get $g))

  ;; acos by Newton's method on cos(g) - y = 0
  (func $acos (param $y f64) (result f64)
    (local $g f64) (local $i i32)
    (local.set $g (f64.sub (f64.sub (f64.const 1.5707963267948966) (local.get $y))
      (f64.div (f64.mul (local.get $y) (f64.mul (local.get $y) (local.get $y))) (f64.const 6))))
    (loop $next
      (local.set $g (f64.add (local.get $g)
        (f64.div (f64.sub (call $cos (local.get $g)) (local.get $y)) (call $sin (local.get $g)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 8))))
    (local.get $g))

  ;; atan by Newton's method on tan(g) - y = 0, written as g = g - (sin g - y cos g) cos g
  (func $atan (param $y f64) (result f64)
    (local $g f64) (local $i i32)
    (local.set $g (local.get $y))
    (loop $next
      (local.set $g (f64.sub (local.get $g)
        (f64.mul
          (f64.sub (call $sin (local.get $g)) (f64.mul (local.get $y) (call $cos (local.get $g))))
          (call $cos (local.get $g)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 12))))
    (local.get $g))

  ;; ---- printing ----
  ;; v as exactly len decimal digits, zero padded on the left
  (func $put_digits (param $v i64) (param $len i32)
    (local $start i32) (local $i i32)
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (if (i32.ge_s (local.get $i) (i32.const 0))
        (then
          (i32.store8 (i32.add (local.get $start) (local.get $i))
            (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
          (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
          (local.set $i (i32.sub (local.get $i) (i32.const 1)))
          (br $digits)))))

  ;; v without leading zeros
  (func $put_u64 (param $v i64)
    (local $len i32) (local $t i64)
    (local.set $len (i32.const 1))
    (local.set $t (local.get $v))
    (loop $count
      (if (i64.ge_u (local.get $t) (i64.const 10))
        (then
          (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
          (local.set $len (i32.add (local.get $len) (i32.const 1)))
          (br $count))))
    (call $put_digits (local.get $v) (local.get $len)))

  ;; x (0 < x < 1e13) rounded to 14 significant digits, an exact tie going to the even digit, without trailing zeros
  (func $put_g14 (param $x f64)
    (local $s f64) (local $p i32) (local $v f64) (local $n f64) (local $d f64) (local $q i64)
    (local $pow i64) (local $i i32) (local $fp i64) (local $len i32)
    (local.set $s (f64.const 1))
    ;; scale so that x * s has 14 digits before the point; s = 10^p
    (loop $up
      (if (f64.lt (f64.mul (local.get $x) (local.get $s)) (f64.const 1e13))
        (then
          (local.set $s (f64.mul (local.get $s) (f64.const 10)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $up))))
    (loop $down
      (if (f64.ge (f64.mul (local.get $x) (local.get $s)) (f64.const 1e14))
        (then
          (local.set $s (f64.div (local.get $s) (f64.const 10)))
          (local.set $p (i32.sub (local.get $p) (i32.const 1)))
          (br $down))))
    (local.set $v (f64.mul (local.get $x) (local.get $s)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; rounding up to 1e14 (15 digits): back to 1e13 with one fewer decimal
    (if (i64.ge_s (local.get $q) (i64.const 100000000000000))
      (then
        (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
        (local.set $p (i32.sub (local.get $p) (i32.const 1)))))
    ;; q = 14 digits, p of them after the decimal point
    (local.set $pow (i64.const 1))
    (local.set $i (i32.const 0))
    (loop $pw
      (if (i32.lt_s (local.get $i) (local.get $p))
        (then
          (local.set $pow (i64.mul (local.get $pow) (i64.const 10)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $pw))))
    (call $put_u64 (i64.div_u (local.get $q) (local.get $pow)))
    (local.set $fp (i64.rem_u (local.get $q) (local.get $pow)))
    (local.set $len (local.get $p))
    ;; drop trailing zeros of the fraction
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 0))
                   (i64.eqz (i64.rem_u (local.get $fp) (i64.const 10))))
        (then
          (local.set $fp (i64.div_u (local.get $fp) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (if (i32.gt_s (local.get $len) (i32.const 0))
      (then
        (call $putc (i32.const 46))
        (call $put_digits (local.get $fp) (local.get $len)))))

  ;; one output line: label, then the two values
  (func $line (param $label i32) (param $n i32) (param $a f64) (param $b f64)
    (call $put_str (local.get $label) (local.get $n))
    (call $put_g14 (local.get $a))
    (call $putc (i32.const 32))
    (call $put_g14 (local.get $b))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (local $pi f64) (local $rad f64) (local $deg f64) (local $r f64) (local $t f64)
    (local.set $pi (f64.const 3.141592653589793))
    (local.set $rad (f64.div (local.get $pi) (f64.const 4)))
    (local.set $deg (f64.const 45))
    ;; radians(deg) = deg * (pi / 180)
    (local.set $r (f64.mul (local.get $deg) (f64.div (local.get $pi) (f64.const 180))))
    (call $line (i32.const 64) (i32.const 6)
      (call $sin (local.get $rad)) (call $sin (local.get $r)))
    (call $line (i32.const 80) (i32.const 8)
      (call $cos (local.get $rad)) (call $cos (local.get $r)))
    (call $line (i32.const 96) (i32.const 9)
      (call $tan (local.get $rad)) (call $tan (local.get $r)))
    ;; degrees(x) = x * (180 / pi)
    (local.set $t (call $asin (call $sin (local.get $rad))))
    (call $line (i32.const 112) (i32.const 9)
      (local.get $t) (f64.mul (local.get $t) (f64.div (f64.const 180) (local.get $pi))))
    (local.set $t (call $acos (call $cos (local.get $rad))))
    (call $line (i32.const 128) (i32.const 11)
      (local.get $t) (f64.mul (local.get $t) (f64.div (f64.const 180) (local.get $pi))))
    (local.set $t (call $atan (call $tan (local.get $rad))))
    (call $line (i32.const 144) (i32.const 12)
      (local.get $t) (f64.mul (local.get $t) (f64.div (f64.const 180) (local.get $pi))))
    (call $flush)))
