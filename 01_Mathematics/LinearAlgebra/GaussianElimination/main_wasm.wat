;; Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The unused permutation sign d is left out. The printer rounds to 14 significant digits (D74, f64.nearest rounds an exact tie
;; to the even digit): it scales the value by a power of ten (exact below 1e22), writes the 14 digits and places the point.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result
  ;;   256..543 matrix A (36 f64, row i column j at 256 + (i*6+j)*8)   544..591 b (6 f64)   592..639 vv (6 f64)   640..663 idx (6 i32)
  ;;   3000..3013 digit scratch   4096.. output buffer (flushed once at the end)
  ;; The input is the 36 numbers of A row by row, then the 6 of b, as f64:
  ;;   1 0 0 0 0 0 / 1 0.63 0.39 0.25 0.16 0.10 / 1 1.26 1.58 1.98 2.49 3.13 / 1 1.88 3.55 6.70 12.62 23.80 /
  ;;   1 2.51 6.32 15.88 39.90 100.28 / 1 3.14 9.87 31.01 97.41 306.02 // -0.01 0.61 0.91 0.99 0.60 0.02
  (data (i32.const 256) "\00\00\00\00\00\00\f0\3f\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\f0\3f\29\5c\8f\c2\f5\28\e4\3f\f6\28\5c\8f\c2\f5\d8\3f\00\00\00\00\00\00\d0\3f\7b\14\ae\47\e1\7a\c4\3f\9a\99\99\99\99\99\b9\3f\00\00\00\00\00\00\f0\3f\29\5c\8f\c2\f5\28\f4\3f\48\e1\7a\14\ae\47\f9\3f\ae\47\e1\7a\14\ae\ff\3f\ec\51\b8\1e\85\eb\03\40\0a\d7\a3\70\3d\0a\09\40\00\00\00\00\00\00\f0\3f\14\ae\47\e1\7a\14\fe\3f\66\66\66\66\66\66\0c\40\cd\cc\cc\cc\cc\cc\1a\40\3d\0a\d7\a3\70\3d\29\40\cd\cc\cc\cc\cc\cc\37\40\00\00\00\00\00\00\f0\3f\14\ae\47\e1\7a\14\04\40\48\e1\7a\14\ae\47\19\40\c3\f5\28\5c\8f\c2\2f\40\33\33\33\33\33\f3\43\40\52\b8\1e\85\eb\11\59\40\00\00\00\00\00\00\f0\3f\1f\85\eb\51\b8\1e\09\40\3d\0a\d7\a3\70\bd\23\40\c3\f5\28\5c\8f\02\3f\40\0a\d7\a3\70\3d\5a\58\40\b8\1e\85\eb\51\20\73\40\7b\14\ae\47\e1\7a\84\bf\85\eb\51\b8\1e\85\e3\3f\1f\85\eb\51\b8\1e\ed\3f\ae\47\e1\7a\14\ae\ef\3f\33\33\33\33\33\33\e3\3f\7b\14\ae\47\e1\7a\94\3f")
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

  ;; print x rounded to 14 significant digits in the shortest form, ".0" on a whole number (Python's repr; x != 0, |x| < 1e14)
  (func $put_f14 (param $x f64)
    (local $a f64) (local $s f64) (local $k i32) (local $lead i32) (local $end i32) (local $z i32)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $s (f64.const 1))
    ;; scale so that a * s has 14 digits before the point; s = 10^k
    (block $b1 (loop $l1
      (br_if $b1 (f64.ge (f64.mul (local.get $a) (local.get $s)) (f64.const 1e13)))
      (local.set $s (f64.mul (local.get $s) (f64.const 10)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br $l1)))
    (block $b2 (loop $l2
      (br_if $b2 (f64.lt (f64.mul (local.get $a) (local.get $s)) (f64.const 1e14)))
      (local.set $s (f64.div (local.get $s) (f64.const 10)))
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (br $l2)))
    (call $fill14 (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $a) (local.get $s)))))
    ;; the number of digits before the point (0 when the value is below 1)
    (if (i32.ge_s (local.get $k) (i32.const 14))
      (then (local.set $lead (i32.const 0)))
      (else (local.set $lead (i32.sub (i32.const 14) (local.get $k)))))
    ;; drop trailing zeros of the fraction
    (local.set $end (i32.const 14))
    (block $b3 (loop $l3
      (br_if $b3 (i32.le_s (local.get $end) (local.get $lead)))
      (br_if $b3 (i32.ne (i32.load8_u (i32.add (i32.const 2999) (local.get $end))) (i32.const 48)))
      (local.set $end (i32.sub (local.get $end) (i32.const 1)))
      (br $l3)))
    (if (i32.eqz (local.get $lead))
      (then
        (call $putc (i32.const 48))
        (call $putc (i32.const 46))
        (local.set $z (i32.sub (local.get $k) (i32.const 14)))
        (block $b4 (loop $l4
          (br_if $b4 (i32.le_s (local.get $z) (i32.const 0)))
          (call $putc (i32.const 48))
          (local.set $z (i32.sub (local.get $z) (i32.const 1)))
          (br $l4)))
        (call $puts (i32.const 3000) (local.get $end)))
      (else
        (call $puts (i32.const 3000) (local.get $lead))
        (call $putc (i32.const 46))
        (if (i32.gt_s (local.get $end) (local.get $lead))
          (then (call $puts (i32.add (i32.const 3000) (local.get $lead)) (i32.sub (local.get $end) (local.get $lead))))
          (else (call $putc (i32.const 48)))))))

  ;; ---- array access ----
  (func $getA (param $i i32) (param $j i32) (result f64)
    (f64.load (i32.add (i32.const 256) (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 6)) (local.get $j)) (i32.const 3)))))
  (func $setA (param $i i32) (param $j i32) (param $v f64)
    (f64.store (i32.add (i32.const 256) (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 6)) (local.get $j)) (i32.const 3))) (local.get $v)))
  (func $getb (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 544) (i32.shl (local.get $i) (i32.const 3)))))
  (func $setb (param $i i32) (param $v f64)
    (f64.store (i32.add (i32.const 544) (i32.shl (local.get $i) (i32.const 3))) (local.get $v)))
  (func $getvv (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 592) (i32.shl (local.get $i) (i32.const 3)))))
  (func $setvv (param $i i32) (param $v f64)
    (f64.store (i32.add (i32.const 592) (i32.shl (local.get $i) (i32.const 3))) (local.get $v)))
  (func $getidx (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 640) (i32.shl (local.get $i) (i32.const 2)))))
  (func $setidx (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 640) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; ---- Lower Upper Decomposition (in place); 0 for a singular matrix ----
  (func $ludcmp (result i32)
    (local $i i32) (local $j i32) (local $k i32) (local $jmax i32)
    (local $max f64) (local $temp f64) (local $sum f64)
    ;; Scaling information
    (loop $sc
      (local.set $max (f64.const 0))
      (local.set $j (i32.const 0))
      (loop $sj
        (local.set $temp (f64.abs (call $getA (local.get $i) (local.get $j))))
        (if (f64.gt (local.get $temp) (local.get $max)) (then (local.set $max (local.get $temp))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $sj (i32.lt_s (local.get $j) (i32.const 6))))
      (if (f64.eq (local.get $max) (f64.const 0)) (then (return (i32.const 0)))) ;; Singular Matrix!
      (call $setvv (local.get $i) (f64.div (f64.const 1) (local.get $max)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $sc (i32.lt_s (local.get $i) (i32.const 6))))
    (local.set $i (i32.const 0))
    (block $done (loop $main
      ;; for j in 0..i: sum = A[j][i] - sum over k < j of A[j][k] * A[k][i]
      (local.set $j (i32.const 0))
      (block $e1 (loop $l1
        (br_if $e1 (i32.ge_s (local.get $j) (local.get $i)))
        (local.set $sum (call $getA (local.get $j) (local.get $i)))
        (local.set $k (i32.const 0))
        (block $e2 (loop $l2
          (br_if $e2 (i32.ge_s (local.get $k) (local.get $j)))
          (local.set $sum (f64.sub (local.get $sum)
            (f64.mul (call $getA (local.get $j) (local.get $k)) (call $getA (local.get $k) (local.get $i)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $l2)))
        (call $setA (local.get $j) (local.get $i) (local.get $sum))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l1)))
      ;; for j in i..6: the same sum over k < i, and the scaled pivot search
      (local.set $jmax (i32.const 0))
      (local.set $max (f64.const 0))
      (local.set $j (local.get $i))
      (block $e3 (loop $l3
        (br_if $e3 (i32.ge_s (local.get $j) (i32.const 6)))
        (local.set $sum (call $getA (local.get $j) (local.get $i)))
        (local.set $k (i32.const 0))
        (block $e4 (loop $l4
          (br_if $e4 (i32.ge_s (local.get $k) (local.get $i)))
          (local.set $sum (f64.sub (local.get $sum)
            (f64.mul (call $getA (local.get $j) (local.get $k)) (call $getA (local.get $k) (local.get $i)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $l4)))
        (call $setA (local.get $j) (local.get $i) (local.get $sum))
        (local.set $temp (f64.mul (call $getvv (local.get $j)) (f64.abs (local.get $sum))))
        (if (f64.ge (local.get $temp) (local.get $max))
          (then (local.set $max (local.get $temp)) (local.set $jmax (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l3)))
      (if (i32.le_s (local.get $i) (local.get $jmax))
        (then
          (local.set $j (i32.const 0))
          (loop $sw
            (local.set $temp (call $getA (local.get $jmax) (local.get $j)))
            (call $setA (local.get $jmax) (local.get $j) (call $getA (local.get $i) (local.get $j)))
            (call $setA (local.get $i) (local.get $j) (local.get $temp))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br_if $sw (i32.lt_s (local.get $j) (i32.const 6))))
          (call $setvv (local.get $jmax) (call $getvv (local.get $i)))))
      (call $setidx (local.get $i) (local.get $jmax))
      (br_if $done (i32.eq (local.get $i) (i32.const 5)))
      (local.set $temp (call $getA (local.get $i) (local.get $i)))
      (if (f64.eq (local.get $temp) (f64.const 0))
        (then
          (local.set $temp (f64.const 1e-20)) ;; in case pivot element is zero
          (call $setA (local.get $i) (local.get $i) (local.get $temp))))
      (local.set $temp (f64.div (f64.const 1) (local.get $temp)))
      (local.set $j (i32.add (local.get $i) (i32.const 1)))
      (block $e5 (loop $l5
        (br_if $e5 (i32.ge_s (local.get $j) (i32.const 6)))
        (call $setA (local.get $j) (local.get $i) (f64.mul (call $getA (local.get $j) (local.get $i)) (local.get $temp)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l5)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $main)))
    (i32.const 1))

  ;; ---- Lower Upper Back Substitution: solves A*x = b in place (b becomes x) ----
  (func $lubksb
    (local $i i32) (local $j i32) (local $ii i32) (local $ix i32) (local $sum f64)
    (local.set $ii (i32.const -1))
    (loop $fw
      (local.set $ix (call $getidx (local.get $i)))
      (local.set $sum (call $getb (local.get $ix)))
      (call $setb (local.get $ix) (call $getb (local.get $i)))
      (if (i32.gt_s (local.get $ii) (i32.const -1))
        (then
          (local.set $j (local.get $ii))
          (block $e1 (loop $l1
            (br_if $e1 (i32.ge_s (local.get $j) (local.get $i)))
            (local.set $sum (f64.sub (local.get $sum)
              (f64.mul (call $getA (local.get $i) (local.get $j)) (call $getb (local.get $j)))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $l1))))
        (else
          (if (f64.ne (local.get $sum) (f64.const 0))
            (then (local.set $ii (local.get $i))))))
      (call $setb (local.get $i) (local.get $sum))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $fw (i32.lt_s (local.get $i) (i32.const 6))))
    (local.set $i (i32.const 5))
    (loop $bw
      (local.set $sum (call $getb (local.get $i)))
      (local.set $j (i32.add (local.get $i) (i32.const 1)))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $j) (i32.const 6)))
        (local.set $sum (f64.sub (local.get $sum)
          (f64.mul (call $getA (local.get $i) (local.get $j)) (call $getb (local.get $j)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l2)))
      (call $setb (local.get $i) (f64.div (local.get $sum) (call $getA (local.get $i) (local.get $i))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $bw (i32.ge_s (local.get $i) (i32.const 0)))))

  (func (export "_start")
    (local $i i32)
    (if (i32.eqz (call $ludcmp)) (then (return)))
    (call $lubksb)
    (call $putc (i32.const 91))
    (loop $pr
      (if (i32.gt_s (local.get $i) (i32.const 0))
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
      (call $put_f14 (call $getb (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pr (i32.lt_s (local.get $i) (i32.const 6))))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10))
    (call $flush)))
