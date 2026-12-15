;; Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Strings are compared bytewise (like Python's < on ASCII text).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   2048.. the text data below
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; the pair being shown: kind 0 = string (pointer and length), kind 1 = int (value in the pointer slot)
  (global $kind (mut i32) (i32.const 0))
  (global $a (mut i32) (i32.const 0))
  (global $alen (mut i32) (i32.const 0))
  (global $b (mut i32) (i32.const 0))
  (global $blen (mut i32) (i32.const 0))

  (data (i32.const 2048) "YUP")      ;; 2048, 3
  (data (i32.const 2052) "BALL")     ;; 2052, 4
  (data (i32.const 2056) "BELL")     ;; 2056, 4
  (data (i32.const 2060) "24")       ;; 2060, 2
  (data (i32.const 2064) "123")      ;; 2064, 3
  (data (i32.const 2080) " is strictly less than ")          ;; 23
  (data (i32.const 2112) " is less than or equal to ")       ;; 26
  (data (i32.const 2144) " is strictly greater than ")      ;; 26
  (data (i32.const 2176) " is greater than or equal to ")   ;; 29
  (data (i32.const 2208) " is equal to ")                     ;; 13
  (data (i32.const 2224) " is not equal to ")                 ;; 17

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; print one value of the pair: 'text' for strings, digits for ints
  (func $show (param $x i32) (param $n i32)
    (if (i32.eqz (global.get $kind))
      (then
        (call $putc (i32.const 39))
        (call $put_str (local.get $x) (local.get $n))
        (call $putc (i32.const 39)))
      (else (call $put_int (local.get $x)))))

  ;; print "<a><message><b>\n" when cond is true
  (func $line (param $cond i32) (param $mp i32) (param $ml i32)
    (if (local.get $cond)
      (then
        (call $show (global.get $a) (global.get $alen))
        (call $put_str (local.get $mp) (local.get $ml))
        (call $show (global.get $b) (global.get $blen))
        (call $putc (i32.const 10)))))

  ;; the six comparison lines for an ordering ord (negative, zero, positive)
  (func $report (param $ord i32)
    (call $putc (i32.const 10))
    (call $line (i32.lt_s (local.get $ord) (i32.const 0)) (i32.const 2080) (i32.const 23))
    (call $line (i32.le_s (local.get $ord) (i32.const 0)) (i32.const 2112) (i32.const 26))
    (call $line (i32.gt_s (local.get $ord) (i32.const 0)) (i32.const 2144) (i32.const 26))
    (call $line (i32.ge_s (local.get $ord) (i32.const 0)) (i32.const 2176) (i32.const 29))
    (call $line (i32.eqz (local.get $ord)) (i32.const 2208) (i32.const 13))
    (call $line (i32.ne (local.get $ord) (i32.const 0)) (i32.const 2224) (i32.const 17)))

  ;; bytewise lexical order of two strings: -1, 0 or 1
  (func $cmp_str (result i32) (local $i i32) (local $n i32) (local $x i32) (local $y i32)
    (local.set $n (select (global.get $alen) (global.get $blen)
      (i32.lt_u (global.get $alen) (global.get $blen))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $x (i32.load8_u (i32.add (global.get $a) (local.get $i))))
        (local.set $y (i32.load8_u (i32.add (global.get $b) (local.get $i))))
        (if (i32.lt_u (local.get $x) (local.get $y)) (then (return (i32.const -1))))
        (if (i32.gt_u (local.get $x) (local.get $y)) (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.lt_u (global.get $alen) (global.get $blen)) (then (return (i32.const -1))))
    (if (i32.gt_u (global.get $alen) (global.get $blen)) (then (return (i32.const 1))))
    (i32.const 0))

  (func $compare_str (param $a i32) (param $al i32) (param $b i32) (param $bl i32)
    (global.set $kind (i32.const 0))
    (global.set $a (local.get $a)) (global.set $alen (local.get $al))
    (global.set $b (local.get $b)) (global.set $blen (local.get $bl))
    (call $report (call $cmp_str)))

  (func $compare_int (param $a i32) (param $b i32)
    (global.set $kind (i32.const 1))
    (global.set $a (local.get $a))
    (global.set $b (local.get $b))
    (call $report (i32.sub (i32.gt_s (local.get $a) (local.get $b)) (i32.lt_s (local.get $a) (local.get $b)))))

  (func (export "_start")
    (call $compare_str (i32.const 2048) (i32.const 3) (i32.const 2048) (i32.const 3))
    (call $compare_str (i32.const 2052) (i32.const 4) (i32.const 2056) (i32.const 4))
    (call $compare_str (i32.const 2060) (i32.const 2) (i32.const 2064) (i32.const 3))
    (call $compare_int (i32.const 24) (i32.const 123))
    (call $compare_int (i32.const 5) (i32.const 5))
    (call $flush))
)
