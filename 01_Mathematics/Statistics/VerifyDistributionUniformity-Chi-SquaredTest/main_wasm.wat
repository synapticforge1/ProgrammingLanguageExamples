;; Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..111 coefs (12 f64)   128.. data sets   192.. texts   4096.. output buffer
  (data (i32.const 128) ;; two data sets of 5 i32
    "\81\0c\03\00" "\d9\0f\03\00" "\b7\0b\03\00" "\4e\0e\03\00" "\e1\0b\03\00"  ;; 199809 200665 199607 200270 199649
    "\4d\f9\07\00" "\e8\ba\03\00" "\cb\22\02\00" "\6b\17\01\00" "\d5\53\00\00") ;; 522573 244456 139979 71531 21461
  (data (i32.const 192) "Data set: [")     ;; 11 bytes
  (data (i32.const 208) "]\0adof: ")       ;; 7 bytes
  (data (i32.const 216) " distance: ")     ;; 11 bytes
  (data (i32.const 232) "\0aprobability: ") ;; 14 bytes
  (data (i32.const 248) "\0auniform?  ")   ;; 11 bytes
  (data (i32.const 264) "Yes\0a")
  (data (i32.const 272) "No\0a")
  (global $out (mut i32) (i32.const 4096))
  (global $A i32 (i32.const 12))
  (global $coefs_ready (mut i32) (i32.const 0))
  (global $aa1 (mut f64) (f64.const 0))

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

  (func $put_int (param $n i64)
    (if (i64.ge_u (local.get $n) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $n) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; x >= 0 with 4 decimals (the values here are never exact ties)
  (func $put_fixed4 (param $x f64)
    (local $v i64) (local $scale i64)
    (local.set $v (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 10000)))))
    (call $put_int (i64.div_u (local.get $v) (i64.const 10000)))
    (call $putc (i32.const 46))
    (local.set $scale (i64.const 1000))
    (loop $d
      (call $put_int (i64.rem_u (i64.div_u (local.get $v) (local.get $scale)) (i64.const 10)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (br_if $d (i64.ne (local.get $scale) (i64.const 0)))))

  ;; ---- exp, ln and pow ----
  ;; Note (WebAssembly): there is no exponential, logarithm or power instruction and WASI offers none, so $exp, $ln and $pow compute them.

  ;; exp(x) for -700 < x < 700: x = k ln 2 + r with |r| <= ln(2)/2, the Taylor series of exp(r), then times 2^k
  (func $exp (param $x f64) (result f64)
    (local $k f64) (local $r f64) (local $i f64) (local $sum f64)
    (local.set $k (f64.nearest (f64.div (local.get $x) (f64.const 0.6931471805599453))))
    ;; ln 2 = 0.693147180369123816490 (its last 21 bits are 0) + 1.90821492927058770002e-10
    (local.set $r (f64.sub
      (f64.sub (local.get $x) (f64.mul (local.get $k) (f64.const 0.693147180369123816490)))
      (f64.mul (local.get $k) (f64.const 1.90821492927058770002e-10))))
    ;; 1 + r (1 + r/2 (1 + r/3 (... (1 + r/16))))
    (local.set $sum (f64.const 1))
    (local.set $i (f64.const 16))
    (loop $next
      (local.set $sum (f64.add (f64.const 1)
        (f64.div (f64.mul (local.get $r) (local.get $sum)) (local.get $i))))
      (local.set $i (f64.sub (local.get $i) (f64.const 1)))
      (br_if $next (f64.ge (local.get $i) (f64.const 1))))
    (f64.mul (local.get $sum)
      (f64.reinterpret_i64 (i64.shl (i64.add (i64.trunc_f64_s (local.get $k)) (i64.const 1023)) (i64.const 52)))))

  ;; ln(x) for a normal x > 0: x = m 2^e with sqrt(1/2) <= m < sqrt(2), and ln(m) = 2 (s + s^3/3 + s^5/5 + ...), s = (m-1)/(m+1)
  (func $ln (param $x f64) (result f64)
    (local $bits i64) (local $e f64) (local $m f64) (local $s f64) (local $s2 f64) (local $n f64) (local $sum f64)
    (local.set $bits (i64.reinterpret_f64 (local.get $x)))
    (local.set $e (f64.convert_i64_s (i64.sub (i64.shr_u (local.get $bits) (i64.const 52)) (i64.const 1023))))
    (local.set $m (f64.reinterpret_i64 (i64.or
      (i64.and (local.get $bits) (i64.const 0x000fffffffffffff)) (i64.const 0x3ff0000000000000))))
    (if (f64.gt (local.get $m) (f64.const 1.4142135623730951))
      (then
        (local.set $m (f64.div (local.get $m) (f64.const 2)))
        (local.set $e (f64.add (local.get $e) (f64.const 1)))))
    (local.set $s (f64.div (f64.sub (local.get $m) (f64.const 1)) (f64.add (local.get $m) (f64.const 1))))
    (local.set $s2 (f64.mul (local.get $s) (local.get $s)))
    ;; 1 + s^2/3 + s^4/5 + ... + s^24/25, from the last term
    (local.set $n (f64.const 25))
    (loop $next
      (local.set $sum (f64.add (f64.mul (local.get $sum) (local.get $s2)) (f64.div (f64.const 1) (local.get $n))))
      (local.set $n (f64.sub (local.get $n) (f64.const 2)))
      (br_if $next (f64.ge (local.get $n) (f64.const 1))))
    (f64.add (f64.mul (local.get $e) (f64.const 0.6931471805599453))
      (f64.mul (f64.mul (f64.const 2) (local.get $s)) (local.get $sum))))

  ;; x^y for x >= 0 and y >= 0
  (func $pow (param $x f64) (param $y f64) (result f64)
    (if (f64.eq (local.get $y) (f64.const 0)) (then (return (f64.const 1))))
    (if (f64.eq (local.get $x) (f64.const 0)) (then (return (f64.const 0))))
    (call $exp (f64.mul (local.get $y) (call $ln (local.get $x)))))

  ;; ---- the test ----
  ;; Numerical integration method, for the one function $f0
  (func $simpson3_8 (param $a f64) (param $b f64) (param $n i32) (result f64)
    (local $j i32) (local $h f64) (local $h1 f64) (local $sum f64)
    (local.set $h (f64.div (f64.sub (local.get $b) (local.get $a)) (f64.convert_i32_s (local.get $n))))
    (local.set $h1 (f64.div (local.get $h) (f64.const 3)))
    (local.set $sum (f64.add (call $f0 (local.get $a)) (call $f0 (local.get $b))))
    (local.set $j (i32.sub (i32.mul (i32.const 3) (local.get $n)) (i32.const 1)))
    (loop $next
      (local.set $sum (f64.add (local.get $sum)
        (f64.mul
          (select (f64.const 3) (f64.const 2) (i32.rem_s (local.get $j) (i32.const 3)))
          (call $f0 (f64.add (local.get $a) (f64.mul (local.get $h1) (f64.convert_i32_s (local.get $j))))))))
      (local.set $j (i32.sub (local.get $j) (i32.const 1)))
      (br_if $next (i32.gt_s (local.get $j) (i32.const 0))))
    (f64.div (f64.mul (local.get $h) (local.get $sum)) (f64.const 8)))

  ;; address of coefs[k]
  (func $coef (param $k i32) (result i32)
    (i32.add (i32.const 16) (i32.shl (local.get $k) (i32.const 3))))

  (func $Gamma_Spouge (param $z f64) (result f64)
    (local $k i32) (local $a f64) (local $kf f64) (local $k1_factrl f64) (local $accum f64)
    (local.set $a (f64.convert_i32_s (global.get $A)))
    (if (i32.eqz (global.get $coefs_ready))
      (then
        (local.set $k1_factrl (f64.const 1))
        (f64.store (call $coef (i32.const 0)) (f64.sqrt (f64.const 6.283185307179586)))
        (local.set $k (i32.const 1))
        (loop $next
          (local.set $kf (f64.convert_i32_s (local.get $k)))
          (f64.store (call $coef (local.get $k))
            (f64.div
              (f64.mul
                (call $exp (f64.sub (local.get $a) (local.get $kf)))
                (call $pow (f64.sub (local.get $a) (local.get $kf)) (f64.sub (local.get $kf) (f64.const 0.5))))
              (local.get $k1_factrl)))
          (local.set $k1_factrl (f64.mul (local.get $k1_factrl) (f64.neg (local.get $kf))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $next (i32.lt_s (local.get $k) (global.get $A))))
        (global.set $coefs_ready (i32.const 1))))

    (local.set $accum (f64.load (call $coef (i32.const 0))))
    (local.set $k (i32.const 1))
    (loop $next
      (local.set $accum (f64.add (local.get $accum)
        (f64.div (f64.load (call $coef (local.get $k))) (f64.add (local.get $z) (f64.convert_i32_s (local.get $k))))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $k) (global.get $A))))
    (local.set $accum (f64.mul (local.get $accum)
      (f64.mul
        (call $exp (f64.neg (f64.add (local.get $z) (local.get $a))))
        (call $pow (f64.add (local.get $z) (local.get $a)) (f64.add (local.get $z) (f64.const 0.5))))))
    (f64.div (local.get $accum) (local.get $z)))

  (func $f0 (param $t f64) (result f64)
    (f64.mul (call $pow (local.get $t) (global.get $aa1)) (call $exp (f64.neg (local.get $t)))))

  (func $GammaIncomplete_Q (param $a f64) (param $x f64) (result f64)
    (local $y f64)
    ;; this cuts off the tail of the integration to speed things up
    (global.set $aa1 (f64.sub (local.get $a) (f64.const 1)))
    (local.set $y (global.get $aa1))
    (block $done (loop $next
      (br_if $done (i32.eqz (f64.gt
        (f64.mul (call $f0 (local.get $y)) (f64.sub (local.get $x) (local.get $y))) (f64.const 2.0e-8))))
      (br_if $done (i32.eqz (f64.lt (local.get $y) (local.get $x))))
      (local.set $y (f64.add (local.get $y) (f64.const 0.4)))
      (br $next)))
    (if (f64.gt (local.get $y) (local.get $x)) (then (local.set $y (local.get $x))))

    ;; 1.5e-2 is the approximate integration step size
    (f64.sub (f64.const 1)
      (f64.div
        (call $simpson3_8 (f64.const 0) (local.get $y) (i32.trunc_f64_s (f64.div (local.get $y) (f64.const 1.5e-2))))
        (call $Gamma_Spouge (local.get $a)))))

  ;; element k of the data set at address ds
  (func $at (param $ds i32) (param $k i32) (result f64)
    (f64.convert_i32_s (i32.load (i32.add (local.get $ds) (i32.shl (local.get $k) (i32.const 2))))))

  (func $chi2UniformDistance (param $ds i32) (param $dslen i32) (result f64)
    (local $expected f64) (local $sum f64) (local $k i32) (local $x f64)
    (loop $next
      (local.set $expected (f64.add (local.get $expected) (call $at (local.get $ds) (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $k) (local.get $dslen))))
    (local.set $expected (f64.div (local.get $expected) (f64.convert_i32_s (local.get $dslen))))

    (local.set $k (i32.const 0))
    (loop $next
      (local.set $x (f64.sub (call $at (local.get $ds) (local.get $k)) (local.get $expected)))
      (local.set $sum (f64.add (local.get $sum) (f64.mul (local.get $x) (local.get $x))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $k) (local.get $dslen))))
    (f64.div (local.get $sum) (local.get $expected)))

  (func $chi2Probability (param $dof i32) (param $distance f64) (result f64)
    (call $GammaIncomplete_Q
      (f64.mul (f64.const 0.5) (f64.convert_i32_s (local.get $dof)))
      (f64.mul (f64.const 0.5) (local.get $distance))))

  (func $chiIsUniform (param $dset i32) (param $dslen i32) (param $significance f64) (result i32)
    (f64.gt
      (call $chi2Probability
        (i32.sub (local.get $dslen) (i32.const 1))
        (call $chi2UniformDistance (local.get $dset) (local.get $dslen)))
      (local.get $significance)))

  (func $report (param $ds i32) (param $dslen i32)
    (local $l i32) (local $dof i32) (local $dist f64)
    (call $puts (i32.const 192) (i32.const 11))
    (loop $next
      (if (local.get $l) (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
      (call $put_int (i64.trunc_f64_s (call $at (local.get $ds) (local.get $l))))
      (local.set $l (i32.add (local.get $l) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $l) (local.get $dslen))))
    (local.set $dist (call $chi2UniformDistance (local.get $ds) (local.get $dslen)))
    (local.set $dof (i32.sub (local.get $dslen) (i32.const 1)))
    (call $puts (i32.const 208) (i32.const 7))
    (call $put_int (i64.extend_i32_s (local.get $dof)))
    (call $puts (i32.const 216) (i32.const 11))
    (call $put_fixed4 (local.get $dist))
    (call $puts (i32.const 232) (i32.const 14))
    (call $put_fixed4 (call $chi2Probability (local.get $dof) (local.get $dist)))
    (call $puts (i32.const 248) (i32.const 11))
    (if (call $chiIsUniform (local.get $ds) (local.get $dslen) (f64.const 0.05))
      (then (call $puts (i32.const 264) (i32.const 4)))
      (else (call $puts (i32.const 272) (i32.const 3)))))

  (func (export "_start")
    (call $report (i32.const 128) (i32.const 5))
    (call $report (i32.const 148) (i32.const 5))
    (call $flush))
)
