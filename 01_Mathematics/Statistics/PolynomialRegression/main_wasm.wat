;; Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
;; Transliterated from main_v.v (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The matrices are flat f64 arrays in linear memory; the degree and the number of points are globals.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..63 text
  ;;   128..171 xs (11 i32)   176..219 ys (11 i32)
  ;;   256.. xp, the powers of x (5 rows of 11 f64)
  ;;   1024.. a (3x3 f64)   1152.. b (3 f64)   1216.. out (3 f64)
  ;;   4096.. output buffer (flushed once at the end)
  (data (i32.const 16) "Coefficients (High to Low): [")  ;; 29 bytes
  (data (i32.const 48) "Equation: ")                     ;; 10 bytes
  ;; xs = 0 1 2 3 4 5 6 7 8 9 10
  (data (i32.const 128) "\00\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\08\00\00\00\09\00\00\00\0a\00\00\00")
  ;; ys = 1 6 17 34 57 86 121 162 209 262 321
  (data (i32.const 176) "\01\00\00\00\06\00\00\00\11\00\00\00\22\00\00\00\39\00\00\00\56\00\00\00\79\00\00\00\a2\00\00\00\d1\00\00\00\06\01\00\00\41\01\00\00")
  (global $len i32 (i32.const 11)) ;; the number of points
  (global $m i32 (i32.const 3))    ;; degree + 1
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

  (func $put_int (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  ;; print x with one decimal (|x| < 2e8)
  (func $put_f1 (param $x f64)
    (local $t i32)
    (local.set $t (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 10)))))
    (if (i32.lt_s (local.get $t) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $t (i32.sub (i32.const 0) (local.get $t)))))
    (call $put_int (i32.div_u (local.get $t) (i32.const 10)))
    (call $putc (i32.const 46))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $t) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; ---- addresses of the array elements ----
  (func $xp (param $k i32) (param $i i32) (result i32)
    (i32.add (i32.const 256) (i32.shl (i32.add (i32.mul (local.get $k) (global.get $len)) (local.get $i)) (i32.const 3))))
  (func $a (param $r i32) (param $c i32) (result i32)
    (i32.add (i32.const 1024) (i32.shl (i32.add (i32.mul (local.get $r) (global.get $m)) (local.get $c)) (i32.const 3))))
  (func $b (param $i i32) (result i32)
    (i32.add (i32.const 1152) (i32.shl (local.get $i) (i32.const 3))))
  (func $res (param $i i32) (result i32)
    (i32.add (i32.const 1216) (i32.shl (local.get $i) (i32.const 3))))

  (func $swap (param $p i32) (param $q i32)
    (local $t f64)
    (local.set $t (f64.load (local.get $p)))
    (f64.store (local.get $p) (f64.load (local.get $q)))
    (f64.store (local.get $q) (local.get $t)))

  ;; solve finds res with a * res = b (a square, non-singular), using Gaussian elimination with partial pivoting;
  ;; a and b are overwritten.
  (func $solve
    (local $col i32) (local $piv i32) (local $r i32) (local $c i32) (local $i i32) (local $factor f64) (local $s f64)
    (loop $cols
      (local.set $piv (local.get $col))
      (local.set $r (i32.add (local.get $col) (i32.const 1)))
      (block $e1 (loop $l1
        (br_if $e1 (i32.ge_s (local.get $r) (global.get $m)))
        (if (f64.gt (f64.abs (f64.load (call $a (local.get $r) (local.get $col))))
                    (f64.abs (f64.load (call $a (local.get $piv) (local.get $col)))))
          (then (local.set $piv (local.get $r))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $l1)))
      (if (i32.ne (local.get $piv) (local.get $col))
        (then
          (local.set $c (i32.const 0))
          (loop $sw
            (call $swap (call $a (local.get $col) (local.get $c)) (call $a (local.get $piv) (local.get $c)))
            (local.set $c (i32.add (local.get $c) (i32.const 1)))
            (br_if $sw (i32.lt_s (local.get $c) (global.get $m))))
          (call $swap (call $b (local.get $col)) (call $b (local.get $piv)))))
      (local.set $r (i32.add (local.get $col) (i32.const 1)))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $r) (global.get $m)))
        (local.set $factor (f64.div (f64.load (call $a (local.get $r) (local.get $col)))
                                    (f64.load (call $a (local.get $col) (local.get $col)))))
        (local.set $c (local.get $col))
        (loop $l3
          (f64.store (call $a (local.get $r) (local.get $c))
            (f64.sub (f64.load (call $a (local.get $r) (local.get $c)))
              (f64.mul (local.get $factor) (f64.load (call $a (local.get $col) (local.get $c))))))
          (local.set $c (i32.add (local.get $c) (i32.const 1)))
          (br_if $l3 (i32.lt_s (local.get $c) (global.get $m))))
        (f64.store (call $b (local.get $r))
          (f64.sub (f64.load (call $b (local.get $r)))
            (f64.mul (local.get $factor) (f64.load (call $b (local.get $col))))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $l2)))
      (local.set $col (i32.add (local.get $col) (i32.const 1)))
      (br_if $cols (i32.lt_s (local.get $col) (global.get $m))))
    ;; back substitution
    (local.set $i (i32.sub (global.get $m) (i32.const 1)))
    (loop $back
      (local.set $s (f64.load (call $b (local.get $i))))
      (local.set $c (i32.add (local.get $i) (i32.const 1)))
      (block $e4 (loop $l4
        (br_if $e4 (i32.ge_s (local.get $c) (global.get $m)))
        (local.set $s (f64.sub (local.get $s)
          (f64.mul (f64.load (call $a (local.get $i) (local.get $c))) (f64.load (call $res (local.get $c))))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $l4)))
      (f64.store (call $res (local.get $i)) (f64.div (local.get $s) (f64.load (call $a (local.get $i) (local.get $i)))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $back (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; polyfit leaves the coefficients of the polynomial minimising the squared error on (xs, ys) in res, lowest power first.
  (func $polyfit
    (local $k i32) (local $i i32) (local $p i32) (local $q i32) (local $s f64)
    ;; Powers of x, computed once: xp[k][i] = xs[i]^k.
    (loop $ks
      (local.set $i (i32.const 0))
      (loop $is
        (f64.store (call $xp (local.get $k) (local.get $i))
          (if (result f64) (i32.eqz (local.get $k))
            (then (f64.const 1))
            (else (f64.mul
              (f64.load (call $xp (i32.sub (local.get $k) (i32.const 1)) (local.get $i)))
              (f64.convert_i32_s (i32.load (i32.add (i32.const 128) (i32.shl (local.get $i) (i32.const 2)))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $is (i32.lt_s (local.get $i) (global.get $len))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $ks (i32.lt_s (local.get $k) (i32.sub (i32.shl (global.get $m) (i32.const 1)) (i32.const 1)))))
    ;; Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    (loop $ps
      (local.set $q (i32.const 0))
      (loop $qs
        (local.set $s (f64.const 0))
        (local.set $i (i32.const 0))
        (loop $sum
          (local.set $s (f64.add (local.get $s) (f64.load (call $xp (i32.add (local.get $p) (local.get $q)) (local.get $i)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $sum (i32.lt_s (local.get $i) (global.get $len))))
        (f64.store (call $a (local.get $p) (local.get $q)) (local.get $s))
        (local.set $q (i32.add (local.get $q) (i32.const 1)))
        (br_if $qs (i32.lt_s (local.get $q) (global.get $m))))
      (local.set $s (f64.const 0))
      (local.set $i (i32.const 0))
      (loop $sum
        (local.set $s (f64.add (local.get $s) (f64.mul
          (f64.convert_i32_s (i32.load (i32.add (i32.const 176) (i32.shl (local.get $i) (i32.const 2)))))
          (f64.load (call $xp (local.get $p) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $sum (i32.lt_s (local.get $i) (global.get $len))))
      (f64.store (call $b (local.get $p)) (local.get $s))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $ps (i32.lt_s (local.get $p) (global.get $m))))
    (call $solve))

  (func (export "_start")
    (call $polyfit)
    (call $puts (i32.const 16) (i32.const 29))
    (call $put_f1 (f64.load (call $res (i32.const 2))))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_f1 (f64.load (call $res (i32.const 1))))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_f1 (f64.load (call $res (i32.const 0))))
    (call $putc (i32.const 93)) (call $putc (i32.const 10))
    (call $puts (i32.const 48) (i32.const 10))
    (call $put_f1 (f64.load (call $res (i32.const 2))))
    (call $putc (i32.const 120)) (call $putc (i32.const 94)) (call $putc (i32.const 50)) ;; x^2
    (call $putc (i32.const 32)) (call $putc (i32.const 43)) (call $putc (i32.const 32))
    (call $put_f1 (f64.load (call $res (i32.const 1))))
    (call $putc (i32.const 120))
    (call $putc (i32.const 32)) (call $putc (i32.const 43)) (call $putc (i32.const 32))
    (call $put_f1 (f64.load (call $res (i32.const 0))))
    (call $putc (i32.const 10))
    (call $flush)))
