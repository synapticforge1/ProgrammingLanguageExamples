;; Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no sin or cos, so they are written here in plain double arithmetic (the angle is reduced to within pi/4 of a
;; multiple of pi/2, then a Taylor series): good to about 1e-16, which is enough because each value is rounded to 14 significant digits (D74).
;; Output: "[1, a, b + ci]"; the printer handles |x| <= 1 (14 decimals, trailing zeros dropped, an exact tie to the even digit, ".0" on a whole number).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        4096..   output buffer (flushed once at the end)
  (data (i32.const 64) ", ")      ;; 64, 2 bytes
  (data (i32.const 66) " + ")     ;; 66, 3 bytes
  (data (i32.const 69) "[1")      ;; 69, 2 bytes
  (global $out (mut i32) (i32.const 4096))
  (global $gc (mut f64) (f64.const 0))
  (global $gs (mut f64) (f64.const 0))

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

  ;; ---- printing: x (|x| <= 1) rounded to 14 decimals, an exact tie going to the even digit, as "d.ddd" without trailing zeros, at least "d.0" ----
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32) (local $frac i64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $v (f64.mul (local.get $x) (f64.const 1e14)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; integer part (0 or 1), then the 14 decimals
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $q) (i64.const 100000000000000)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 100000000000000)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (i32.const 14))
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

  (func (export "_start")
    (local $n i32) (local $k i32) (local $a f64) (local $r f64) (local $im f64)
    (local.set $n (i32.const 1))
    (loop $nloop
      (call $puts (i32.const 69) (i32.const 2))
      (local.set $k (i32.const 1))
      (block $kend
        (loop $kloop
          (br_if $kend (i32.ge_s (local.get $k) (local.get $n)))
          (local.set $a (f64.div
            (f64.mul (f64.convert_i32_s (i32.mul (local.get $k) (i32.const 2))) (f64.const 3.141592653589793))
            (f64.convert_i32_s (local.get $n))))
          (call $trig (local.get $a))
          (local.set $r (global.get $gc))
          (local.set $im (global.get $gs))
          (if (f64.lt (f64.abs (local.get $r)) (f64.const 1e-6)) (then (local.set $r (f64.const 0))))
          (if (f64.lt (f64.abs (local.get $im)) (f64.const 1e-6)) (then (local.set $im (f64.const 0))))
          (call $puts (i32.const 64) (i32.const 2))
          (if (f64.eq (local.get $im) (f64.const 0))
            (then (call $put_f64 (local.get $r)))
            (else
              (if (f64.eq (local.get $r) (f64.const 0))
                (then (call $put_f64 (local.get $im)) (call $putc (i32.const 105)))
                (else
                  (call $put_f64 (local.get $r))
                  (call $puts (i32.const 66) (i32.const 3))
                  (call $put_f64 (local.get $im))
                  (call $putc (i32.const 105))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $kloop)))
      (call $putc (i32.const 93))
      (call $putc (i32.const 10))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $nloop (i32.le_s (local.get $n) (i32.const 5))))
    (call $flush)))
