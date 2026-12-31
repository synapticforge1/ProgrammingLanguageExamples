;; Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
;; $cos reduces x by multiples of pi/2 (split in two parts, so the product is exact for the small
;; multiples used here) and sums the Taylor series of cos or sin on [-pi/4, pi/4] until the terms no longer matter.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..95 coef (10 f64)   128.. texts   4096.. output buffer
  (data (i32.const 128) "Approximation:\0a\09 x \09 func(x) \09 approx \09 |diff| < 1e-12\0a") ;; 55 bytes
  (data (i32.const 192) "yes\0a")
  (data (i32.const 200) "no\0a")
  (global $out (mut i32) (i32.const 4096))
  (global $pi f64 (f64.const 3.141592653589793))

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

  ;; a tab, then x (0 <= x < 10) with the given number of decimals (never an exact tie here)
  (func $put_fixed (param $x f64) (param $decimals i32)
    (local $scale i64) (local $v i64) (local $i i32)
    (local.set $scale (i64.const 1))
    (local.set $i (local.get $decimals))
    (loop $s
      (local.set $scale (i64.mul (local.get $scale) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $s (local.get $i)))
    (local.set $v (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.convert_i64_s (local.get $scale))))))
    (call $putc (i32.const 9))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
    (call $putc (i32.const 46))
    (loop $d
      (local.set $v (i64.rem_u (local.get $v) (local.get $scale)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
      (br_if $d (i64.gt_u (local.get $scale) (i64.const 1))))
    (call $putc (i32.const 32)))

  ;; ---- cosine ----
  ;; first + the terms that follow it: each is the one before times -r2 / (k (k+1)), with k = k0, k0 + 2, ...
  (func $series (param $first f64) (param $r2 f64) (param $k f64) (result f64)
    (local $term f64) (local $sum f64)
    (local.set $term (local.get $first))
    (loop $next
      (local.set $term (f64.div (f64.mul (local.get $term) (f64.neg (local.get $r2)))
        (f64.mul (local.get $k) (f64.add (local.get $k) (f64.const 1)))))
      (local.set $sum (f64.add (local.get $sum) (local.get $term)))
      (local.set $k (f64.add (local.get $k) (f64.const 2)))
      (br_if $next (f64.gt (f64.abs (local.get $term)) (f64.const 1e-20))))
    (f64.add (local.get $first) (local.get $sum)))

  ;; Note (WebAssembly): there is no cosine instruction and WASI offers none, so $cos computes it.
  (func $cos (param $x f64) (result f64)
    (local $q f64) (local $n i32) (local $r f64) (local $r2 f64) (local $v f64)
    (local.set $q (f64.nearest (f64.div (local.get $x) (f64.const 1.5707963267948966))))
    ;; pi/2 = 1.5707963267341256 (33 bits) + 6.077100506506192e-11
    (local.set $r (f64.sub
      (f64.sub (local.get $x) (f64.mul (local.get $q) (f64.const 0x1.921fb544p+0)))
      (f64.mul (local.get $q) (f64.const 0x1.0b4611a626331p-34))))
    (local.set $r2 (f64.mul (local.get $r) (local.get $r)))
    (local.set $n (i32.and (i32.trunc_f64_s (local.get $q)) (i32.const 3)))
    ;; quarter turns: 0 cos r, 1 -sin r, 2 -cos r, 3 sin r
    (local.set $v (if (result f64) (i32.and (local.get $n) (i32.const 1))
      (then (call $series (local.get $r) (local.get $r2) (f64.const 2)))
      (else (call $series (f64.const 1) (local.get $r2) (f64.const 1)))))
    (if (result f64) (i32.or (i32.eq (local.get $n) (i32.const 1)) (i32.eq (local.get $n) (i32.const 2)))
      (then (f64.neg (local.get $v)))
      (else (local.get $v))))

  ;; ---- Chebyshev ----
  (func $test_func (param $x f64) (result f64)
    (call $cos (local.get $x)))

  (func $mapper (param $x f64) (param $min_x f64) (param $max_x f64) (param $min_to f64) (param $max_to f64) (result f64)
    (f64.add
      (f64.mul
        (f64.div (f64.sub (local.get $x) (local.get $min_x)) (f64.sub (local.get $max_x) (local.get $min_x)))
        (f64.sub (local.get $max_to) (local.get $min_to)))
      (local.get $min_to)))

  ;; address of coef[i]
  (func $at (param $i i32) (result i32)
    (i32.add (i32.const 16) (i32.shl (local.get $i) (i32.const 3))))

  (func $cheb_coef (param $n i32) (param $min f64) (param $max f64)
    (local $i i32) (local $j i32) (local $nf f64) (local $k f64) (local $node f64) (local $f f64)
    (local.set $nf (f64.convert_i32_s (local.get $n)))
    (loop $li ;; the memory starts at zero, so coef does too
      (local.set $k (f64.add (f64.convert_i32_s (local.get $i)) (f64.const 0.5)))
      ;; Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
      (local.set $node (call $cos (f64.div (f64.mul (global.get $pi) (local.get $k)) (local.get $nf))))
      (local.set $f (f64.div
        (f64.mul
          (call $test_func (call $mapper (local.get $node) (f64.const -1) (f64.const 1) (local.get $min) (local.get $max)))
          (f64.const 2))
        (local.get $nf)))
      (local.set $j (i32.const 0))
      (loop $lj
        (f64.store (call $at (local.get $j))
          (f64.add (f64.load (call $at (local.get $j)))
            (f64.mul (local.get $f)
              (call $cos (f64.div
                (f64.mul (f64.mul (global.get $pi) (f64.convert_i32_s (local.get $j))) (local.get $k))
                (local.get $nf))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $lj (i32.lt_s (local.get $j) (local.get $n))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $li (i32.lt_s (local.get $i) (local.get $n)))))

  (func $cheb_approx (param $x f64) (param $n i32) (param $min f64) (param $max f64) (result f64)
    (local $x_mapped f64) (local $two_x f64) (local $p0 f64) (local $p1 f64) (local $p2 f64) (local $res f64) (local $i i32)
    (local.set $x_mapped (call $mapper (local.get $x) (local.get $min) (local.get $max) (f64.const -1) (f64.const 1)))
    (if (i32.eqz (local.get $n)) (then (return (f64.const 0))))
    (if (i32.eq (local.get $n) (i32.const 1))
      (then (return (f64.div (f64.load (call $at (i32.const 0))) (f64.const 2)))))
    (local.set $p0 (f64.const 1)) ;; T_0(x)
    (local.set $p1 (local.get $x_mapped)) ;; T_1(x)
    (local.set $res (f64.add
      (f64.div (f64.load (call $at (i32.const 0))) (f64.const 2))
      (f64.mul (f64.load (call $at (i32.const 1))) (local.get $p1))))
    (local.set $two_x (f64.mul (f64.const 2) (local.get $x_mapped)))
    (local.set $i (i32.const 2))
    (block $done (loop $l
      (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
      (local.set $p2 (f64.sub (f64.mul (local.get $two_x) (local.get $p1)) (local.get $p0)))
      (local.set $res (f64.add (local.get $res) (f64.mul (f64.load (call $at (local.get $i))) (local.get $p2))))
      (local.set $p0 (local.get $p1))
      (local.set $p1 (local.get $p2))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)))
    (local.get $res))

  (func (export "_start")
    (local $i i32) (local $x f64) (local $f f64) (local $approx f64)
    (call $cheb_coef (i32.const 10) (f64.const 0) (f64.const 1))
    (call $puts (i32.const 128) (i32.const 55))
    (loop $l
      (local.set $x (call $mapper (f64.convert_i32_s (local.get $i)) (f64.const 0) (f64.const 20) (f64.const 0) (f64.const 1)))
      (local.set $f (call $test_func (local.get $x)))
      (local.set $approx (call $cheb_approx (local.get $x) (i32.const 10) (f64.const 0) (f64.const 1)))
      (call $put_fixed (local.get $x) (i32.const 3))
      (call $put_fixed (local.get $f) (i32.const 10))
      (call $put_fixed (local.get $approx) (i32.const 10))
      (call $putc (i32.const 9))
      (if (f64.lt (f64.abs (f64.sub (local.get $approx) (local.get $f))) (f64.const 1e-12))
        (then (call $puts (i32.const 192) (i32.const 4)))
        (else (call $puts (i32.const 200) (i32.const 3))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.le_s (local.get $i) (i32.const 20))))
    (call $flush))
)
