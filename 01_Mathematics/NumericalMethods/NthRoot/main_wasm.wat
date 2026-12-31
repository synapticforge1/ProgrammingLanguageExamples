;; Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..51 inputs (3 rows of i32: precision, n, x)
  ;;   64..  text   256..319 digit scratch   1024.. output buffer (flushed once at the end)
  ;; The inputs are 10 5 34 / 20 10 42 / 30 2 5
  (data (i32.const 16) "\0a\00\00\00\05\00\00\00\22\00\00\00\14\00\00\00\0a\00\00\00\2a\00\00\00\1e\00\00\00\02\00\00\00\05\00\00\00")
  (data (i32.const 64) "Nth Root:\n")        ;; 10 bytes
  (data (i32.const 80) "identity")            ;; 8
  (data (i32.const 96) "square root")         ;; 11
  (data (i32.const 112) "cube root")          ;; 9
  (data (i32.const 128) "th root")            ;; 7
  (data (i32.const 144) " of ")               ;; 4
  (data (i32.const 160) " at precision ")     ;; 14
  (data (i32.const 176) " -> ")               ;; 4
  (global $out (mut i32) (i32.const 1024))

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

  (func $put_int (param $v i64)
    (if (i64.ge_u (local.get $v) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $v) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; print the exact value of x (1 <= x < 2^53) rounded to $places decimals (1 to 64), a tie going to the even digit
  ;; Note (WebAssembly): there is no float-to-text conversion, so the digits are worked out with 64-bit integers:
  ;; the fraction of such a double is a whole number of 1/2^52 (4503599627370496 = 2^52)
  (func $put_fixed (param $x f64) (param $places i32)
    (local $whole i64) (local $frac i64) (local $i i32) (local $d i32)
    (local.set $whole (i64.trunc_f64_u (local.get $x)))
    (local.set $frac (i64.trunc_f64_u
      (f64.mul (f64.sub (local.get $x) (f64.trunc (local.get $x))) (f64.const 4503599627370496))))
    (loop $digit
      (local.set $frac (i64.mul (local.get $frac) (i64.const 10)))
      (i32.store8 (i32.add (i32.const 256) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.shr_u (local.get $frac) (i64.const 52)))))
      (local.set $frac (i64.and (local.get $frac) (i64.const 4503599627370495)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $digit (i32.lt_s (local.get $i) (local.get $places))))
    ;; round up when the rest is above one half, or exactly one half after an odd digit ('0' is 48, an even number)
    (if (i32.or
          (i64.gt_u (local.get $frac) (i64.const 2251799813685248))
          (i32.and
            (i64.eq (local.get $frac) (i64.const 2251799813685248))
            (i32.and (i32.load8_u (i32.add (i32.const 255) (local.get $i))) (i32.const 1))))
      (then
        (block $done
          (loop $carry
            (if (i32.eqz (local.get $i))
              (then
                (local.set $whole (i64.add (local.get $whole) (i64.const 1)))
                (br $done)))
            (local.set $i (i32.sub (local.get $i) (i32.const 1)))
            (local.set $d (i32.load8_u (i32.add (i32.const 256) (local.get $i))))
            (if (i32.ne (local.get $d) (i32.const 57))
              (then
                (i32.store8 (i32.add (i32.const 256) (local.get $i)) (i32.add (local.get $d) (i32.const 1)))
                (br $done)))
            (i32.store8 (i32.add (i32.const 256) (local.get $i)) (i32.const 48))
            (br $carry)))))
    (call $put_int (local.get $whole))
    (call $putc (i32.const 46))
    (call $puts (i32.const 256) (local.get $places)))

  ;; Note (WebAssembly): there is no power instruction and WASI offers none, so $pow multiplies x by itself e times
  (func $pow (param $x f64) (param $e i32) (result f64)
    (local $r f64)
    (local.set $r (f64.const 1))
    (block $end
      (loop $next
        (br_if $end (i32.le_s (local.get $e) (i32.const 0)))
        (local.set $r (f64.mul (local.get $r) (local.get $x)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $next)))
    (local.get $r))

  (func $nth_root (param $precision i32) (param $n i32) (param $x f64) (result f64)
    (local $nf f64) (local $a f64) (local $b f64) (local $threshold f64)
    (local.set $nf (f64.convert_i32_s (local.get $n)))
    (local.set $a (f64.div (local.get $x) (local.get $nf)))
    (local.set $threshold (f64.div (f64.const 1) (call $pow (f64.const 10) (local.get $precision))))
    (block $end
      (loop $step
        ;; Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        (local.set $b (f64.mul
          (f64.div (f64.const 1) (local.get $nf))
          (f64.add
            (f64.mul (f64.sub (local.get $nf) (f64.const 1)) (local.get $a))
            (f64.div (local.get $x) (call $pow (local.get $a) (i32.sub (local.get $n) (i32.const 1)))))))
        (br_if $end (f64.lt (f64.abs (f64.sub (local.get $a) (local.get $b))) (local.get $threshold)))
        (local.set $a (local.get $b))
        (br $step)))
    (local.get $b))

  (func $root_name (param $n i32)
    (if (i32.eq (local.get $n) (i32.const 1)) (then (call $puts (i32.const 80) (i32.const 8)) (return)))
    (if (i32.eq (local.get $n) (i32.const 2)) (then (call $puts (i32.const 96) (i32.const 11)) (return)))
    (if (i32.eq (local.get $n) (i32.const 3)) (then (call $puts (i32.const 112) (i32.const 9)) (return)))
    (call $put_int (i64.extend_i32_u (local.get $n)))
    (call $puts (i32.const 128) (i32.const 7)))

  (func (export "_start")
    (local $row i32) (local $i i32) (local $start i32) (local $precision i32) (local $n i32) (local $x i32)
    (call $puts (i32.const 64) (i32.const 10))
    (loop $dash
      (call $putc (i32.const 45))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $dash (i32.lt_s (local.get $i) (i32.const 50))))
    (call $putc (i32.const 10))
    (local.set $row (i32.const 16))
    (loop $rows
      (local.set $precision (i32.load (local.get $row)))
      (local.set $n (i32.load offset=4 (local.get $row)))
      (local.set $x (i32.load offset=8 (local.get $row)))
      (local.set $start (global.get $out))
      (call $root_name (local.get $n))
      (call $puts (i32.const 144) (i32.const 4))
      (call $put_int (i64.extend_i32_u (local.get $x)))
      (call $puts (i32.const 160) (i32.const 14))
      (call $put_int (i64.extend_i32_u (local.get $precision)))
      ;; pad the description to 40 characters
      (block $wide
        (loop $pad
          (br_if $wide (i32.ge_s (i32.sub (global.get $out) (local.get $start)) (i32.const 40)))
          (call $putc (i32.const 32))
          (br $pad)))
      (call $puts (i32.const 176) (i32.const 4))
      (call $put_fixed
        (call $nth_root (local.get $precision) (local.get $n) (f64.convert_i32_s (local.get $x)))
        (local.get $precision))
      (call $putc (i32.const 10))
      (local.set $row (i32.add (local.get $row) (i32.const 12)))
      (br_if $rows (i32.lt_s (local.get $row) (i32.const 52))))
    (call $flush)))
