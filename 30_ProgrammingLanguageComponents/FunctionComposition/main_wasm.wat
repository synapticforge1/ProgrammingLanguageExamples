;; Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no sin, cos, asin, acos or pow, so they are written here in plain double arithmetic (Taylor series,
;; Newton's method, exp/ln): good to about 1e-15, which is enough because each value is rounded to 14 significant digits (D74).
;; compose is a record (g, f) of table indices in memory; calling it does call_indirect f, then g.
;; Output: "[a, b, c]"; the printer handles values 0 < x < 1 (14 decimals, trailing zeros dropped, an exact tie to the even digit).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   512..    compose records (8 bytes each)      4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 512))

  (type $ff (func (param f64) (result f64)))
  (table 6 funcref)
  (elem (i32.const 0) $f_sin $f_asin $f_cos $f_acos $f_cube $f_cuberoot)

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- sin and cos by Taylor series (|x| up to about 2) ----
  (func $f_sin (param $x f64) (result f64)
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

  (func $f_cos (param $x f64) (result f64)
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

  ;; asin by Newton's method on sin(g) - y = 0
  (func $f_asin (param $y f64) (result f64)
    (local $g f64) (local $i i32)
    (local.set $g (f64.add (local.get $y)
      (f64.div (f64.mul (local.get $y) (f64.mul (local.get $y) (local.get $y))) (f64.const 6))))
    (loop $next
      (local.set $g (f64.sub (local.get $g)
        (f64.div (f64.sub (call $f_sin (local.get $g)) (local.get $y)) (call $f_cos (local.get $g)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 8))))
    (local.get $g))

  ;; acos by Newton's method on cos(g) - y = 0
  (func $f_acos (param $y f64) (result f64)
    (local $g f64) (local $i i32)
    (local.set $g (f64.sub (f64.sub (f64.const 1.5707963267948966) (local.get $y))
      (f64.div (f64.mul (local.get $y) (f64.mul (local.get $y) (local.get $y))) (f64.const 6))))
    (loop $next
      (local.set $g (f64.add (local.get $g)
        (f64.div (f64.sub (call $f_cos (local.get $g)) (local.get $y)) (call $f_sin (local.get $g)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 8))))
    (local.get $g))

  ;; ---- exp, ln and pow ----
  (func $exp (param $z f64) (result f64)
    (local $k f64) (local $r f64) (local $t f64) (local $s f64) (local $i i32)
    (local.set $k (f64.nearest (f64.div (local.get $z) (f64.const 0.6931471805599453))))
    (local.set $r (f64.sub (local.get $z) (f64.mul (local.get $k) (f64.const 0.6931471805599453))))
    (local.set $t (f64.const 1))
    (local.set $s (f64.const 1))
    (local.set $i (i32.const 1))
    (loop $next
      (local.set $t (f64.div (f64.mul (local.get $t) (local.get $r)) (f64.convert_i32_s (local.get $i))))
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $i) (i32.const 20))))
    ;; times 2^k, built from the exponent bits
    (f64.mul (local.get $s) (f64.reinterpret_i64
      (i64.shl (i64.add (i64.trunc_f64_s (local.get $k)) (i64.const 1023)) (i64.const 52)))))

  ;; ln x by Newton's method on exp(l) = x, from a start built out of x's exponent bits
  (func $ln (param $x f64) (result f64)
    (local $bits i64) (local $m f64) (local $l f64) (local $e f64) (local $i i32)
    (local.set $bits (i64.reinterpret_f64 (local.get $x)))
    (local.set $m (f64.sub (f64.reinterpret_i64
      (i64.or (i64.and (local.get $bits) (i64.const 0xFFFFFFFFFFFFF)) (i64.const 0x3FF0000000000000))) (f64.const 1)))
    (local.set $l (f64.add
      (f64.mul
        (f64.convert_i64_s (i64.sub (i64.and (i64.shr_u (local.get $bits) (i64.const 52)) (i64.const 2047)) (i64.const 1023)))
        (f64.const 0.6931471805599453))
      (f64.sub (local.get $m) (f64.mul (f64.const 0.5) (f64.mul (local.get $m) (local.get $m))))))
    (loop $next
      (local.set $e (call $exp (local.get $l)))
      (local.set $l (f64.add (local.get $l) (f64.div (f64.sub (local.get $x) (local.get $e)) (local.get $e))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (i32.const 8))))
    (local.get $l))

  ;; x^y = exp(y ln x) for x > 0
  (func $pow (param $x f64) (param $y f64) (result f64)
    (call $exp (f64.mul (local.get $y) (call $ln (local.get $x)))))

  (func $f_cube (param $x f64) (result f64)
    (call $pow (local.get $x) (f64.const 3)))

  ;; 1 / 3.0, the double nearest one third
  (func $f_cuberoot (param $x f64) (result f64)
    (call $pow (local.get $x) (f64.div (f64.const 1) (f64.const 3))))

  ;; ---- compose: a record of two table indices ----
  (func $compose (param $g i32) (param $f i32) (result i32)
    (local $p i32)
    (local.set $p (global.get $heap))
    (i32.store (local.get $p) (local.get $g))
    (i32.store offset=4 (local.get $p) (local.get $f))
    (global.set $heap (i32.add (local.get $p) (i32.const 8)))
    (local.get $p))

  ;; g(f(x))
  (func $call (param $c i32) (param $x f64) (result f64)
    (call_indirect (type $ff)
      (call_indirect (type $ff) (local.get $x) (i32.load offset=4 (local.get $c)))
      (i32.load (local.get $c))))

  ;; ---- printing: x (0 < x < 1) rounded to 14 decimals, an exact tie going to the even digit, as "0.ddd" without trailing zeros ----
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32)
    (local.set $v (f64.mul (local.get $x) (f64.const 1e14)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (i32.const 14))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $q) (i64.const 10))))
        (then
          (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (call $putc (i32.const 48))
    (call $putc (i32.const 46))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $q) (i64.const 10)))))
      (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  (func (export "_start")
    (local $sin_asin i32) (local $cos_acos i32) (local $cube_root i32)
    (local.set $sin_asin (call $compose (i32.const 0) (i32.const 1)))
    (local.set $cos_acos (call $compose (i32.const 2) (i32.const 3)))
    (local.set $cube_root (call $compose (i32.const 4) (i32.const 5)))
    (call $putc (i32.const 91)) ;; '['
    (call $put_f64 (call $call (local.get $sin_asin) (f64.const 0.5)))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_f64 (call $call (local.get $cos_acos) (f64.const 0.5)))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_f64 (call $call (local.get $cube_root) (f64.const 0.5)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))
    (call $flush)))
