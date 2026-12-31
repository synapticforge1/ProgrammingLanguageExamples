;; Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Johnson-Trotter as in main_py.py, but each permutation's term is added to the determinant's sum as soon as it is produced
;; (the same terms in the same order) instead of being kept in a list. The printer writes |x| < 1e14 with up to 14 decimals,
;; trailing zeros dropped, ".0" on a whole number (D74; the results here are exact whole numbers).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..31 p   48..63 q   80..95 d      (four i32 each: permutation, inverse permutation, direction)
  ;;   256..383 matrix m (16 f64)   384..511 numerator matrix   512..543 right-hand side d (4 f64)   544..575 results (4 f64)
  ;;   1024..1043 input data as signed bytes: m row by row, then d      1100.. constant strings
  ;;   3000..3031 digit scratch    4096..   output buffer (flushed once at the end)
  (data (i32.const 1024) "\02\ff\05\01\03\02\02\fa\01\03\03\ff\05\fe\fd\03\fd\e0\d1\31")
  (data (i32.const 1100) "w = ")     ;; 1100, 4 bytes
  (data (i32.const 1104) ", x = ")   ;; 1104, 6 bytes
  (data (i32.const 1110) ", y = ")   ;; 1110, 6 bytes
  (data (i32.const 1116) ", z = ")   ;; 1116, 6 bytes
  (global $out (mut i32) (i32.const 4096))
  (global $sign (mut i32) (i32.const 1))
  (global $sum (mut f64) (f64.const 0))
  (global $cur (mut i32) (i32.const 0))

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

  ;; write v as exactly n decimal digits (zero padded)
  (func $put_digits (param $v i64) (param $n i32)
    (local $i i32)
    (local.set $i (i32.sub (local.get $n) (i32.const 1)))
    (loop $d
      (i32.store8 (i32.add (i32.const 3000) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $d (i32.ge_s (local.get $i) (i32.const 0))))
    (call $puts (i32.const 3000) (local.get $n)))

  (func $put_f64 (param $x f64)
    (local $ip i64) (local $f i64) (local $n i32) (local $t i64) (local $len i32)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $ip (i64.trunc_f64_s (local.get $x)))
    ;; number of digits of the integer part (at least 1)
    (local.set $n (i32.const 1))
    (local.set $t (local.get $ip))
    (block $dn (loop $dl
      (br_if $dn (i64.lt_u (local.get $t) (i64.const 10)))
      (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br $dl)))
    (call $put_digits (local.get $ip) (local.get $n))
    (call $putc (i32.const 46))
    ;; the fraction to 14 decimals, an exact tie going to the even digit (f64.nearest)
    (local.set $f (i64.trunc_f64_s (f64.nearest (f64.mul (f64.sub (local.get $x) (f64.convert_i64_s (local.get $ip))) (f64.const 1e14)))))
    (if (i64.eqz (local.get $f))
      (then (call $putc (i32.const 48)))
      (else
        (local.set $len (i32.const 14))
        (block $tz (loop $tl
          (br_if $tz (i64.ne (i64.rem_u (local.get $f) (i64.const 10)) (i64.const 0)))
          (local.set $f (i64.div_u (local.get $f) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $tl)))
        (call $put_digits (local.get $f) (local.get $len)))))

  ;; ---- Johnson-Trotter over n = 4 ----
  (func $geti (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))
  (func $seti (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; a leaf of the recursion: one permutation, its term sign * product of m[j][p[j]]
  (func $leaf
    (local $j i32) (local $prod f64)
    (local.set $prod (f64.const 1))
    (loop $jl
      (local.set $prod (f64.mul (local.get $prod)
        (f64.load (i32.add (global.get $cur)
          (i32.shl (i32.add (i32.shl (local.get $j) (i32.const 2)) (call $geti (i32.const 16) (local.get $j))) (i32.const 3))))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $jl (i32.lt_s (local.get $j) (i32.const 4))))
    (global.set $sum (f64.add (global.get $sum)
      (f64.mul (f64.convert_i32_s (global.get $sign)) (local.get $prod)))))

  (func $permute (param $k i32)
    (local $i i32) (local $qk i32) (local $idx i32) (local $z i32)
    (if (i32.ge_s (local.get $k) (i32.const 4))
      (then
        (call $leaf)
        (global.set $sign (i32.sub (i32.const 0) (global.get $sign)))
        (return)))
    (call $permute (i32.add (local.get $k) (i32.const 1)))
    (block $done (loop $lp
      (br_if $done (i32.ge_s (local.get $i) (local.get $k)))
      (local.set $qk (call $geti (i32.const 48) (local.get $k)))
      (local.set $idx (i32.add (local.get $qk) (call $geti (i32.const 80) (local.get $k))))
      (local.set $z (call $geti (i32.const 16) (local.get $idx)))
      (call $seti (i32.const 16) (local.get $qk) (local.get $z))
      (call $seti (i32.const 16) (local.get $idx) (local.get $k))
      (call $seti (i32.const 48) (local.get $z) (local.get $qk))
      (call $seti (i32.const 48) (local.get $k) (local.get $idx))
      (call $permute (i32.add (local.get $k) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $lp)))
    (call $seti (i32.const 80) (local.get $k)
      (i32.sub (i32.const 0) (call $geti (i32.const 80) (local.get $k)))))

  ;; determinant of the 4x4 matrix at $base
  (func $det (param $base i32) (result f64)
    (local $i i32)
    (global.set $cur (local.get $base))
    (loop $il
      (call $seti (i32.const 16) (local.get $i) (local.get $i))
      (call $seti (i32.const 48) (local.get $i) (local.get $i))
      (call $seti (i32.const 80) (local.get $i) (i32.const -1))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (i32.const 4))))
    (global.set $sign (i32.const 1))
    (global.set $sum (f64.const 0))
    (call $permute (i32.const 0))
    (global.get $sum))

  (func (export "_start")
    (local $i i32) (local $j i32) (local $divisor f64)
    ;; input: the signed bytes become f64
    (loop $in
      (f64.store (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 3)))
        (f64.convert_i32_s (i32.load8_s (i32.add (i32.const 1024) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $in (i32.lt_s (local.get $i) (i32.const 16))))
    (local.set $i (i32.const 0))
    (loop $in2
      (f64.store (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 3)))
        (f64.convert_i32_s (i32.load8_s (i32.add (i32.const 1040) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $in2 (i32.lt_s (local.get $i) (i32.const 4))))
    (local.set $divisor (call $det (i32.const 256)))
    ;; for each column i: copy m, replace column i by d, divide the determinant by the divisor
    (local.set $i (i32.const 0))
    (loop $col
      (local.set $j (i32.const 0))
      (loop $cp
        (f64.store (i32.add (i32.const 384) (i32.shl (local.get $j) (i32.const 3)))
          (f64.load (i32.add (i32.const 256) (i32.shl (local.get $j) (i32.const 3)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $cp (i32.lt_s (local.get $j) (i32.const 16))))
      (local.set $j (i32.const 0))
      (loop $rp
        (f64.store
          (i32.add (i32.const 384) (i32.shl (i32.add (i32.shl (local.get $j) (i32.const 2)) (local.get $i)) (i32.const 3)))
          (f64.load (i32.add (i32.const 512) (i32.shl (local.get $j) (i32.const 3)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $rp (i32.lt_s (local.get $j) (i32.const 4))))
      (f64.store (i32.add (i32.const 544) (i32.shl (local.get $i) (i32.const 3)))
        (f64.div (call $det (i32.const 384)) (local.get $divisor)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $col (i32.lt_s (local.get $i) (i32.const 4))))
    (call $puts (i32.const 1100) (i32.const 4))
    (call $put_f64 (f64.load (i32.const 544)))
    (call $puts (i32.const 1104) (i32.const 6))
    (call $put_f64 (f64.load (i32.const 552)))
    (call $puts (i32.const 1110) (i32.const 6))
    (call $put_f64 (f64.load (i32.const 560)))
    (call $puts (i32.const 1116) (i32.const 6))
    (call $put_f64 (f64.load (i32.const 568)))
    (call $putc (i32.const 10))
    (call $flush)))
