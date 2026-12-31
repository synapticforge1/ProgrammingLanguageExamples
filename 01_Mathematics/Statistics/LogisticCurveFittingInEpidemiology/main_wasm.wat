;; Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..     text pieces
  ;;   256..    the 97 daily totals, i32 each
  ;;   1024..   output buffer (flushed once at the end)
  (data (i32.const 16) "The r for the world Covid-19 data is: [") ;; 39 bytes
  (data (i32.const 64) "] , with covariance of [[") ;; 25 bytes
  (data (i32.const 96) "]]\nThe calculated R0 is then [") ;; 30 bytes
  (data (i32.const 128) "]\n") ;; 2 bytes
  (data (i32.const 256)
    "\1b\00\00\00\1b\00\00\00\1b\00\00\00\2c\00\00\00\2c\00\00\00\3b\00\00\00\3b\00\00\00" ;; 27, 27, 27, 44, 44, 59, 59
    "\3b\00\00\00\3b\00\00\00\3b\00\00\00\3b\00\00\00\3b\00\00\00\3b\00\00\00\3c\00\00\00" ;; 59, 59, 59, 59, 59, 59, 60
    "\3c\00\00\00\3d\00\00\00\3d\00\00\00\42\00\00\00\53\00\00\00\db\00\00\00\ef\00\00\00" ;; 60, 61, 61, 66, 83, 219, 239
    "\88\01\00\00\16\02\00\00\77\02\00\00\81\03\00\00\46\05\00\00\e7\07\00\00\04\0b\00\00" ;; 392, 534, 631, 897, 1350, 2023, 2820
    "\eb\11\00\00\b3\17\00\00\8f\1e\00\00\62\26\00\00\aa\2e\00\00\da\38\00\00\dc\43\00\00" ;; 4587, 6067, 7823, 9826, 11946, 14554, 17372
    "\87\50\00\00\ca\5f\00\00\71\6e\00\00\03\7b\00\00\75\88\00\00\b0\92\00\00\5c\9e\00\00" ;; 20615, 24522, 28273, 31491, 34933, 37552, 40540
    "\61\a8\00\00\79\b0\00\00\a8\eb\00\00\1f\fc\00\00\1f\06\01\00\91\0e\01\00\a4\16\01\00" ;; 43105, 45177, 60328, 64543, 67103, 69265, 71332
    "\6f\1e\01\00\b7\25\01\00\cb\27\01\00\af\2b\01\00\ec\2f\01\00\dc\33\01\00\eb\35\01\00" ;; 73327, 75191, 75723, 76719, 77804, 78812, 79339
    "\04\39\01\00\63\3c\01\00\b5\40\01\00\a5\45\01\00\d3\4c\01\00\f0\53\01\00\ec\5b\01\00" ;; 80132, 80995, 82101, 83365, 85203, 87024, 89068
    "\28\62\01\00\95\6b\01\00\54\74\01\00\7c\7f\01\00\f5\8e\01\00\60\9d\01\00\7f\ac\01\00" ;; 90664, 93077, 95316, 98172, 102133, 105824, 109695
    "\38\be\01\00\52\cf\01\00\39\ea\01\00\dc\0a\02\00\7b\2f\02\00\47\4f\02\00\fa\8d\02\00" ;; 114232, 118610, 125497, 133852, 143227, 151367, 167418
    "\80\bf\02\00\14\f9\02\00\9e\40\03\00\bc\b2\03\00\02\23\04\00\dd\a7\04\00\d5\28\05\00" ;; 180096, 194836, 213150, 242364, 271106, 305117, 338133
    "\3e\c4\05\00\4d\5c\06\00\51\24\07\00\97\0d\08\00\58\07\09\00\e2\05\0a\00\59\ea\0a\00" ;; 377918, 416845, 468049, 527767, 591704, 656866, 715353
    "\44\de\0b\00\6c\fd\0c\00\b4\2a\0e\00\39\43\0f\00\c6\82\10\00\7c\ec\11\00" ;; 777796, 851308, 928436, 1000249, 1082054, 1174652
  )
  (global $count i32 (i32.const 97))
  (global $K f64 (f64.const 7.8e9))
  (global $n0 f64 (f64.const 27))
  (global $out (mut i32) (i32.const 1024))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $at i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $at) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; v in decimal, with zeros in front up to $width digits
  (func $put_u64 (param $v i64) (param $width i32)
    (if (i32.or (i64.ge_u (local.get $v) (i64.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_u64 (i64.div_u (local.get $v) (i64.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  ;; Note (WebAssembly): there is no float-to-text conversion, so $put_fixed and $put_exp round to a whole number of
  ;; last digits and place the point.
  ;; "%.*f" of x >= 0
  (func $put_fixed (param $x f64) (param $decimals i32)
    (local $unit i64) (local $n i64) (local $i i32)
    (local.set $unit (i64.const 1))
    (local.set $i (local.get $decimals))
    (loop $power
      (local.set $unit (i64.mul (local.get $unit) (i64.const 10)))
      (br_if $power (local.tee $i (i32.sub (local.get $i) (i32.const 1)))))
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.convert_i64_s (local.get $unit))))))
    (call $put_u64 (i64.div_u (local.get $n) (local.get $unit)) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_u64 (i64.rem_u (local.get $n) (local.get $unit)) (local.get $decimals)))

  ;; "%.3e" of 0 < x < 1
  (func $put_exp (param $x f64)
    (local $e i32)
    (loop $scale
      (local.set $x (f64.mul (local.get $x) (f64.const 10)))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))
      (br_if $scale (f64.lt (local.get $x) (f64.const 1))))
    (call $put_fixed (local.get $x) (i32.const 3))
    (call $putc (i32.const 101)) ;; e
    (call $putc (i32.const 45))  ;; -
    (call $put_u64 (i64.extend_i32_u (local.get $e)) (i32.const 2)))

  ;; Note (WebAssembly): there is no exponential instruction and WASI offers none, so $exp computes it:
  ;; x = k ln 2 + s with |s| <= ln 2 / 2, then the Taylor series of e^s, times 2^k (|x| < 700).
  (func $exp (param $x f64) (result f64)
    (local $k f64) (local $s f64) (local $sum f64) (local $n f64)
    (local.set $k (f64.nearest (f64.mul (local.get $x) (f64.const 1.4426950408889634)))) ;; 1 / ln 2
    ;; ln 2 in two parts, so that k ln 2 loses no digits
    (local.set $s (f64.sub
      (f64.sub (local.get $x) (f64.mul (local.get $k) (f64.const 6.93147180369123816490e-01)))
      (f64.mul (local.get $k) (f64.const 1.90821492927058770002e-10))))
    ;; 1 + s/1 (1 + s/2 (1 + s/3 (...)))
    (local.set $sum (f64.const 1))
    (local.set $n (f64.const 14))
    (loop $term
      (local.set $sum (f64.add (f64.const 1) (f64.div (f64.mul (local.get $s) (local.get $sum)) (local.get $n))))
      (local.set $n (f64.sub (local.get $n) (f64.const 1)))
      (br_if $term (f64.gt (local.get $n) (f64.const 0))))
    ;; 2^k from its exponent bits
    (f64.mul (local.get $sum)
      (f64.reinterpret_i64 (i64.shl (i64.add (i64.trunc_f64_s (local.get $k)) (i64.const 1023)) (i64.const 52)))))

  ;; ---- the fit ----
  ;; 1 + n0 * (eri - 1) / K
  (func $denom (param $eri f64) (result f64)
    (f64.add (f64.const 1)
      (f64.div (f64.mul (global.get $n0) (f64.sub (local.get $eri) (f64.const 1))) (global.get $K))))

  ;; the sum of the squared residuals for growth rate r
  (func $f (param $r f64) (result f64)
    (local $sq f64) (local $i i32) (local $eri f64) (local $diff f64)
    (loop $day
      (local.set $eri (call $exp (f64.mul (local.get $r) (f64.convert_i32_s (local.get $i)))))
      (local.set $diff (f64.sub
        (f64.div (f64.mul (global.get $n0) (local.get $eri)) (call $denom (local.get $eri)))
        (f64.convert_i32_s (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2)))))))
      (local.set $sq (f64.add (local.get $sq) (f64.mul (local.get $diff) (local.get $diff))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $day (i32.lt_s (local.get $i) (global.get $count))))
    (local.get $sq))

  ;; steps of delta downhill: doubled until neither side is lower, halved from then on
  (func $solve (param $guess f64) (param $epsilon f64) (result f64)
    (local $delta f64) (local $f0 f64) (local $factor f64) (local $nf f64)
    (local.set $delta (select (local.get $guess) (f64.const 1) (f64.ne (local.get $guess) (f64.const 0))))
    (local.set $f0 (call $f (local.get $guess)))
    (local.set $factor (f64.const 2))
    (block $done
      (loop $next
        (br_if $done (f64.le (local.get $delta) (local.get $epsilon)))
        (br_if $done (f64.eq (local.get $guess) (f64.sub (local.get $guess) (local.get $delta))))
        (local.set $nf (call $f (f64.sub (local.get $guess) (local.get $delta))))
        (if (f64.lt (local.get $nf) (local.get $f0))
          (then
            (local.set $f0 (local.get $nf))
            (local.set $guess (f64.sub (local.get $guess) (local.get $delta))))
          (else
            (local.set $nf (call $f (f64.add (local.get $guess) (local.get $delta))))
            (if (f64.lt (local.get $nf) (local.get $f0))
              (then
                (local.set $f0 (local.get $nf))
                (local.set $guess (f64.add (local.get $guess) (local.get $delta))))
              (else
                (local.set $factor (f64.const 0.5))))))
        (local.set $delta (f64.mul (local.get $delta) (local.get $factor)))
        (br $next)))
    (local.get $guess))

  ;; the variance of the residuals, f(r) / (count - 1), divided by the sum of the squared slopes d guess / d r
  (func $covariance (param $r f64) (result f64)
    (local $slopes f64) (local $i i32) (local $t f64) (local $eri f64) (local $d f64) (local $slope f64)
    (loop $day
      (local.set $t (f64.convert_i32_s (local.get $i)))
      (local.set $eri (call $exp (f64.mul (local.get $r) (local.get $t))))
      (local.set $d (call $denom (local.get $eri)))
      ;; n0 * t * eri * (1 - n0 / K) / (d * d)
      (local.set $slope (f64.div
        (f64.mul
          (f64.mul (f64.mul (global.get $n0) (local.get $t)) (local.get $eri))
          (f64.sub (f64.const 1) (f64.div (global.get $n0) (global.get $K))))
        (f64.mul (local.get $d) (local.get $d))))
      (local.set $slopes (f64.add (local.get $slopes) (f64.mul (local.get $slope) (local.get $slope))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $day (i32.lt_s (local.get $i) (global.get $count))))
    (f64.div
      (f64.div (call $f (local.get $r)) (f64.convert_i32_s (i32.sub (global.get $count) (i32.const 1))))
      (local.get $slopes)))

  (func (export "_start")
    (local $r f64)
    (local.set $r (call $solve (f64.const 0.5) (f64.const 0)))
    (call $put_str (i32.const 16) (i32.const 39))
    (call $put_fixed (local.get $r) (i32.const 8))
    (call $put_str (i32.const 64) (i32.const 25))
    (call $put_exp (call $covariance (local.get $r)))
    (call $put_str (i32.const 96) (i32.const 30))
    (call $put_fixed (call $exp (f64.mul (f64.const 12) (local.get $r))) (i32.const 7))
    (call $put_str (i32.const 128) (i32.const 2))
    (call $flush)))
