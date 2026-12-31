;; Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The shifted and scaled copy of D is not stored: each of its coefficients is computed when it is subtracted from N.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..39 digit scratch
  ;;   64..95 N (4 f64; becomes the remainder)   96..127 D (4 f64)   128..159 q (4 f64, starts as zeros)
  ;;   256.. text   1024.. output buffer (flushed once at the end)
  ;; N = -42 0 -12 1, D = -3 1 0 0 (coefficient of x^0 first)
  (data (i32.const 64) "\00\00\00\00\00\00\45\c0\00\00\00\00\00\00\00\00\00\00\00\00\00\00\28\c0\00\00\00\00\00\00\f0\3f")
  (data (i32.const 96) "\00\00\00\00\00\00\08\c0\00\00\00\00\00\00\f0\3f\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 256) "POLYNOMIAL LONG DIVISION\0a  ") ;; 27 bytes
  (data (i32.const 288) " / ")                           ;; 3 bytes
  (data (i32.const 296) " =\0a ")                        ;; 4 bytes
  (data (i32.const 304) " remainder ")                   ;; 11 bytes
  (global $out (mut i32) (i32.const 1024))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $p) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; print a whole number, with ".0" when $dot is set; a value with a fraction (this data gives none) traps
  (func $put_num (param $x f64) (param $dot i32)
    (local $v i64) (local $p i32)
    (if (f64.ne (local.get $x) (f64.trunc (local.get $x))) (then (unreachable)))
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (local.set $v (i64.trunc_f64_u (f64.abs (local.get $x))))
    (local.set $p (i32.const 40))
    (loop $digit
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digit (i64.ne (local.get $v) (i64.const 0))))
    (call $puts (local.get $p) (i32.sub (i32.const 40) (local.get $p)))
    (if (local.get $dot)
      (then
        (call $putc (i32.const 46))
        (call $putc (i32.const 48)))))

  ;; print the $len coefficients at $poly as "[a, b, c]"
  (func $show (param $poly i32) (param $len i32) (param $dot i32)
    (local $i i32)
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $len)))
        (if (local.get $i)
          (then
            (call $putc (i32.const 44))
            (call $putc (i32.const 32))))
        (call $put_num (call $get (local.get $poly) (local.get $i)) (local.get $dot))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)))

  ;; ---- polynomials: f64 coefficients at $poly ----
  (func $at (param $poly i32) (param $i i32) (result i32)
    (i32.add (local.get $poly) (i32.shl (local.get $i) (i32.const 3))))
  (func $get (param $poly i32) (param $i i32) (result f64)
    (f64.load (call $at (local.get $poly) (local.get $i))))

  ;; the index of the last non-zero coefficient below $len, -1 when there is none
  (func $degree (param $poly i32) (param $len i32) (result i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (br_if $done (f64.ne (call $get (local.get $poly) (i32.sub (local.get $len) (i32.const 1))) (f64.const 0)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1))) ;; normalize
        (br $next)))
    (i32.sub (local.get $len) (i32.const 1)))

  ;; divides N by D: q gets the quotient, N becomes the remainder; returns the lengths of both
  (func $poly_div (result i32 i32)
    (local $dD i32) (local $dN i32) (local $qlen i32) (local $shift i32) (local $i i32) (local $mult f64)
    (local.set $dD (call $degree (i32.const 96) (i32.const 4)))
    (local.set $dN (call $degree (i32.const 64) (i32.const 4)))
    (if (i32.lt_s (local.get $dD) (i32.const 0)) (then (unreachable))) ;; division by zero
    (local.set $qlen (i32.const 1))
    (if (i32.ge_s (local.get $dN) (local.get $dD)) (then (local.set $qlen (local.get $dN))))
    (block $done
      (loop $next
        (br_if $done (i32.lt_s (local.get $dN) (local.get $dD)))
        (local.set $shift (i32.sub (local.get $dN) (local.get $dD)))
        (local.set $mult (f64.div (call $get (i32.const 64) (local.get $dN)) (call $get (i32.const 96) (local.get $dD))))
        (f64.store (call $at (i32.const 128) (local.get $shift)) (local.get $mult))
        ;; N = N - D shifted right by $shift, times mult
        (local.set $i (i32.const 0))
        (loop $sub
          (f64.store (call $at (i32.const 64) (i32.add (local.get $i) (local.get $shift)))
            (f64.sub
              (call $get (i32.const 64) (i32.add (local.get $i) (local.get $shift)))
              (f64.mul (call $get (i32.const 96) (local.get $i)) (local.get $mult))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $sub (i32.le_s (local.get $i) (local.get $dD))))
        (local.set $dN (call $degree (i32.const 64) (i32.add (local.get $dN) (i32.const 1))))
        (br $next)))
    (local.get $qlen)
    (i32.add (local.get $dN) (i32.const 1)))

  (func (export "_start")
    (local $qlen i32) (local $rlen i32)
    (call $puts (i32.const 256) (i32.const 27))
    (call $show (i32.const 64) (i32.const 4) (i32.const 0))
    (call $puts (i32.const 288) (i32.const 3))
    (call $show (i32.const 96) (i32.const 4) (i32.const 0))
    (call $puts (i32.const 296) (i32.const 4))
    (call $poly_div)
    (local.set $rlen)
    (local.set $qlen)
    (call $show (i32.const 128) (local.get $qlen) (i32.const 1))
    (call $puts (i32.const 304) (i32.const 11))
    (call $show (i32.const 64) (local.get $rlen) (i32.const 1))
    (call $putc (i32.const 10))
    (call $flush)))
