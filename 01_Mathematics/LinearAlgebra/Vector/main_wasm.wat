;; Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no atan, sin or cos (sqrt is built in), so they are written here in plain double arithmetic (atan: the angle is
;; halved twice with x / (1 + sqrt(1 + x*x)), then a Taylor series; sin and cos: reduced to within pi/4 of a multiple of pi/2, then a
;; Taylor series): good to about 1e-16, which is enough because each value is rounded to 14 significant digits (D74).
;; The printer handles 0.99999 <= x < 10 (13 decimals = 14 significant digits, trailing zeros dropped, an exact tie to the even digit, ".0" on a whole number).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "Pretty print:\n")      ;; 64, 14 bytes
  (data (i32.const 80) "Addition:\n")          ;; 80, 10 bytes
  (data (i32.const 96) "Subtraction:\n")       ;; 96, 13 bytes
  (data (i32.const 112) "Multiplication:\n")  ;; 112, 16 bytes
  (data (i32.const 132) "Division:\n")         ;; 132, 10 bytes
  (data (i32.const 144) "Vector(slope=")       ;; 144, 13 bytes
  (data (i32.const 160) ", length=")          ;; 160, 9 bytes
  (data (i32.const 176) ")\n")                ;; 176, 2 bytes
  (global $out (mut i32) (i32.const 4096))
  (global $gc (mut f64) (f64.const 0))
  (global $gs (mut f64) (f64.const 0))
  (global $os (mut f64) (f64.const 0))   ;; result slope of $vadd
  (global $ol (mut f64) (f64.const 0))   ;; result length of $vadd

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

  ;; ---- cos and sin into $gc and $gs ----
  (func $trig (param $a f64)
    (local $k f64) (local $x f64) (local $x2 f64) (local $t f64) (local $c f64) (local $s f64) (local $i i32) (local $n f64)
    (local.set $k (f64.nearest (f64.div (local.get $a) (f64.const 1.5707963267948966))))
    (local.set $x (f64.sub (local.get $a) (f64.mul (local.get $k) (f64.const 1.5707963267948966))))
    (local.set $x2 (f64.mul (local.get $x) (local.get $x)))
    ;; cos x = sum (-1)^i x^2i / (2i)!
    (local.set $t (f64.const 1))
    (local.set $c (f64.const 1))
    (local.set $i (i32.const 1))
    (loop $cl
      (local.set $n (f64.convert_i32_s (i32.mul (i32.const 2) (local.get $i))))
      (local.set $t (f64.neg (f64.div (f64.mul (local.get $t) (local.get $x2))
        (f64.mul (f64.sub (local.get $n) (f64.const 1)) (local.get $n)))))
      (local.set $c (f64.add (local.get $c) (local.get $t)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cl (i32.le_s (local.get $i) (i32.const 12))))
    ;; sin x = sum (-1)^i x^(2i+1) / (2i+1)!
    (local.set $t (local.get $x))
    (local.set $s (local.get $x))
    (local.set $i (i32.const 1))
    (loop $sl
      (local.set $n (f64.convert_i32_s (i32.mul (i32.const 2) (local.get $i))))
      (local.set $t (f64.neg (f64.div (f64.mul (local.get $t) (local.get $x2))
        (f64.mul (local.get $n) (f64.add (local.get $n) (f64.const 1))))))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $sl (i32.le_s (local.get $i) (i32.const 12))))
    ;; rotate by k quarter turns
    (block $done
      (block $q3 (block $q2 (block $q1 (block $q0
        (br_table $q0 $q1 $q2 $q3 (i32.and (i32.trunc_f64_s (local.get $k)) (i32.const 3))))
        ;; quarter 0
        (global.set $gc (local.get $c)) (global.set $gs (local.get $s)) (br $done))
        ;; quarter 1
        (global.set $gc (f64.neg (local.get $s))) (global.set $gs (local.get $c)) (br $done))
        ;; quarter 2
        (global.set $gc (f64.neg (local.get $c))) (global.set $gs (f64.neg (local.get $s))) (br $done))
      ;; quarter 3
      (global.set $gc (local.get $s)) (global.set $gs (f64.neg (local.get $c)))))

  ;; ---- atan x for x >= 0 ----
  (func $atan (param $x f64) (result f64)
    (local $inv i32) (local $h i32) (local $x2 f64) (local $t f64) (local $sum f64) (local $i i32) (local $r f64)
    (if (f64.gt (local.get $x) (f64.const 1))
      (then (local.set $inv (i32.const 1)) (local.set $x (f64.div (f64.const 1) (local.get $x)))))
    ;; halve the angle twice: atan x = 2 atan (x / (1 + sqrt (1 + x*x)))
    (loop $halve
      (local.set $x (f64.div (local.get $x)
        (f64.add (f64.const 1) (f64.sqrt (f64.add (f64.const 1) (f64.mul (local.get $x) (local.get $x)))))))
      (local.set $h (i32.add (local.get $h) (i32.const 1)))
      (br_if $halve (i32.lt_s (local.get $h) (i32.const 2))))
    ;; atan x = sum (-1)^i x^(2i+1) / (2i+1)
    (local.set $x2 (f64.mul (local.get $x) (local.get $x)))
    (local.set $t (local.get $x))
    (local.set $sum (local.get $x))
    (local.set $i (i32.const 1))
    (loop $tl
      (local.set $t (f64.neg (f64.mul (local.get $t) (local.get $x2))))
      (local.set $sum (f64.add (local.get $sum)
        (f64.div (local.get $t) (f64.convert_i32_s (i32.add (i32.mul (i32.const 2) (local.get $i)) (i32.const 1))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $tl (i32.le_s (local.get $i) (i32.const 20))))
    (local.set $r (f64.mul (local.get $sum) (f64.const 4)))
    (if (local.get $inv)
      (then (local.set $r (f64.sub (f64.const 1.5707963267948966) (local.get $r)))))
    (local.get $r))

  ;; ---- the vector of slope s and length l: x = l sin (atan s), y = l cos (atan s), as main_py.py ----
  (func $vx (param $s f64) (param $l f64) (result f64)
    (call $trig (call $atan (local.get $s)))
    (f64.mul (local.get $l) (global.get $gs)))

  (func $vy (param $s f64) (param $l f64) (result f64)
    (call $trig (call $atan (local.get $s)))
    (f64.mul (local.get $l) (global.get $gc)))

  ;; (s1, l1) + (s2, l2) into $os and $ol
  (func $vadd (param $s1 f64) (param $l1 f64) (param $s2 f64) (param $l2 f64)
    (local $nx f64) (local $ny f64)
    (local.set $nx (f64.add (call $vx (local.get $s1) (local.get $l1)) (call $vx (local.get $s2) (local.get $l2))))
    (local.set $ny (f64.add (call $vy (local.get $s1) (local.get $l1)) (call $vy (local.get $s2) (local.get $l2))))
    (global.set $os (f64.div (local.get $ny) (local.get $nx)))
    (global.set $ol (f64.sqrt (f64.add (f64.mul (local.get $nx) (local.get $nx)) (f64.mul (local.get $ny) (local.get $ny))))))

  ;; ---- printing: x (0.99999 <= x < 10) rounded to 14 significant digits, an exact tie going to the even digit, as "d.ddd" without trailing zeros, at least "d.0" ----
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32) (local $frac i64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $v (f64.mul (local.get $x) (f64.const 1e13)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; integer part (one digit), then the 13 decimals
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $q) (i64.const 10000000000000)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 10000000000000)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (i32.const 13))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $frac) (i64.const 10))))
        (then
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; "Vector(slope=..., length=...)" and a newline
  (func $show (param $s f64) (param $l f64)
    (call $puts (i32.const 144) (i32.const 13))
    (call $put_f64 (local.get $s))
    (call $puts (i32.const 160) (i32.const 9))
    (call $put_f64 (local.get $l))
    (call $puts (i32.const 176) (i32.const 2)))

  (func (export "_start")
    (local $s2 f64) (local $l2 f64)
    ;; v1 = Vector(1, 1)
    (call $puts (i32.const 64) (i32.const 14))
    (call $show (f64.const 1) (f64.const 1))
    (call $putc (i32.const 10))
    ;; v2 = v1 + v1
    (call $puts (i32.const 80) (i32.const 10))
    (call $vadd (f64.const 1) (f64.const 1) (f64.const 1) (f64.const 1))
    (local.set $s2 (global.get $os))
    (local.set $l2 (global.get $ol))
    (call $show (local.get $s2) (local.get $l2))
    (call $putc (i32.const 10))
    ;; v2 - v1 = v2 + (-v1)
    (call $puts (i32.const 96) (i32.const 13))
    (call $vadd (local.get $s2) (local.get $l2) (f64.const 1) (f64.const -1))
    (call $show (global.get $os) (global.get $ol))
    (call $putc (i32.const 10))
    ;; v1 * 2
    (call $puts (i32.const 112) (i32.const 16))
    (call $show (f64.const 1) (f64.mul (f64.const 1) (f64.const 2)))
    (call $putc (i32.const 10))
    ;; v2 / 2 = v2 * (1 / 2)
    (call $puts (i32.const 132) (i32.const 10))
    (call $show (local.get $s2) (f64.mul (local.get $l2) (f64.div (f64.const 1) (f64.const 2))))
    (call $flush)))
