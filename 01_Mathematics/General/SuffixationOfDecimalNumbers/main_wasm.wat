;; Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). WebAssembly has no log, float parser or float formatter, so the suffix is found by comparing with base^(step*k), the number is parsed by hand and $fixed rounds a scaled value and inserts the point. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   128..191 reversed digits         256..319 text of a fixed-point number
  ;;   512..623 suffix table, 8 bytes each: length byte, then the letters
  ;;   700      " None"                 2048.. the test inputs
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 512) "\00")
  (data (i32.const 520) "\01K")
  (data (i32.const 528) "\01M")
  (data (i32.const 536) "\01G")
  (data (i32.const 544) "\01T")
  (data (i32.const 552) "\01P")
  (data (i32.const 560) "\01E")
  (data (i32.const 568) "\01Z")
  (data (i32.const 576) "\01Y")
  (data (i32.const 584) "\01X")
  (data (i32.const 592) "\01W")
  (data (i32.const 600) "\01V")
  (data (i32.const 608) "\01U")
  (data (i32.const 616) "\06googol")
  (data (i32.const 700) " None")
  (data (i32.const 2048) "87,654,321")
  (data (i32.const 2058) "-998,877,665,544,332,211,000")
  (data (i32.const 2086) "+112,233")
  (data (i32.const 2094) "16,777,216")
  (data (i32.const 2104) "456,789,100,000,000")
  (data (i32.const 2123) "456,789,100,000,000")
  (data (i32.const 2142) "456,789,100,000,000")
  (data (i32.const 2161) "456,789,100,000.000e+00")
  (data (i32.const 2184) "+16777216")
  (data (i32.const 2193) "1.2e101")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  ;; non-negative integer
  (func $put_int (param $v i32) (local $p i32)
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

  ;; ---- the algorithm ----
  ;; base^e as a float, by repeated multiplication
  (func $power (param $base f64) (param $e i32) (result f64) (local $r f64)
    (local.set $r (f64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $e) (i32.const 0)))
        (local.set $r (f64.mul (local.get $r) (local.get $base)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $next)))
    (local.get $r))

  ;; value with $d decimals as text at 256; returns its length.
  ;; scale by 10^d, round to an integer, write the digits reversed at 128, then copy them forward with the point
  (func $fixed (param $v f64) (param $d i32) (result i32)
    (local $s i64) (local $n i32) (local $i i32) (local $len i32)
    (local.set $s (i64.trunc_f64_u
      (f64.floor (f64.add (f64.mul (local.get $v) (call $power (f64.const 10) (local.get $d))) (f64.const 0.5)))))
    (loop $digits
      (i32.store8 (i32.add (i32.const 128) (local.get $n))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $s) (i64.const 10)))))
      (local.set $s (i64.div_u (local.get $s) (i64.const 10)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $digits (i32.or (i64.ne (local.get $s) (i64.const 0)) (i32.le_s (local.get $n) (local.get $d)))))
    (local.set $i (local.get $n))
    (block $done
      (loop $copy
        (br_if $done (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (if (i32.and (i32.gt_s (local.get $d) (i32.const 0))
                     (i32.eq (local.get $i) (i32.sub (local.get $d) (i32.const 1))))
          (then
            (i32.store8 (i32.add (i32.const 256) (local.get $len)) (i32.const 46))
            (local.set $len (i32.add (local.get $len) (i32.const 1)))))
        (i32.store8 (i32.add (i32.const 256) (local.get $len))
          (i32.load8_u (i32.add (i32.const 128) (local.get $i))))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $copy)))
    (local.get $len))

  ;; writes the suffized number; $digits < 0: not given
  (func $suffize (param $ptr i32) (param $len i32) (param $digits i32) (param $base i32)
    (local $i i32) (local $c i32) (local $started i32) (local $sign i32) (local $mode i32)
    (local $seen_dot i32) (local $frac i32) (local $e i32) (local $eneg i32) (local $m f64)
    (local $x i32) (local $value f64) (local $idx i32) (local $ed i32) (local $k i32)
    (local $fb f64) (local $flen i32)
    ;; parse: optional sign, digits with an optional point, optional e+-digits; commas and spaces skipped
    (block $parsed
      (loop $scan
        (br_if $parsed (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (block $next
          (br_if $next (i32.or (i32.eq (local.get $c) (i32.const 44)) (i32.eq (local.get $c) (i32.const 32))))
          (if (i32.eqz (local.get $started))
            (then
              (local.set $started (i32.const 1))
              (if (i32.or (i32.eq (local.get $c) (i32.const 43)) (i32.eq (local.get $c) (i32.const 45)))
                (then
                  (local.set $sign (local.get $c))
                  (br $next)))))
          (if (i32.eqz (local.get $mode))
            (then
              (if (i32.eq (local.get $c) (i32.const 46))
                (then (local.set $seen_dot (i32.const 1)))
                (else
                  (if (i32.or (i32.eq (local.get $c) (i32.const 101)) (i32.eq (local.get $c) (i32.const 69)))
                    (then (local.set $mode (i32.const 1)))
                    (else
                      (local.set $m (f64.add (f64.mul (local.get $m) (f64.const 10))
                        (f64.convert_i32_s (i32.sub (local.get $c) (i32.const 48)))))
                      (local.set $frac (i32.add (local.get $frac) (local.get $seen_dot))))))))
            (else
              (if (i32.eq (local.get $c) (i32.const 45))
                (then (local.set $eneg (i32.const 1)))
                (else
                  (if (i32.ne (local.get $c) (i32.const 43))
                    (then
                      (local.set $e (i32.add (i32.mul (local.get $e) (i32.const 10))
                        (i32.sub (local.get $c) (i32.const 48)))))))))))
        (br $scan)))
    (local.set $x (i32.sub (select (i32.sub (i32.const 0) (local.get $e)) (local.get $e) (local.get $eneg))
                           (local.get $frac)))
    (if (i32.ge_s (local.get $x) (i32.const 0))
      (then (local.set $value (f64.mul (local.get $m) (call $power (f64.const 10) (local.get $x)))))
      (else (local.set $value (f64.div (local.get $m)
        (call $power (f64.const 10) (i32.sub (i32.const 0) (local.get $x)))))))
    ;; the suffix: the largest k with value >= base^(step*k)
    (local.set $ed (select (i32.const 10) (i32.const 3) (i32.eq (local.get $base) (i32.const 2))))
    (local.set $fb (f64.convert_i32_s (local.get $base)))
    (if (i32.and (i32.eq (local.get $base) (i32.const 10))
                 (f64.ge (local.get $value) (call $power (f64.const 10) (i32.const 100))))
      (then
        (local.set $idx (i32.const 13))
        (local.set $value (f64.div (local.get $value) (call $power (f64.const 10) (i32.const 100)))))
      (else
        (if (f64.gt (local.get $value) (f64.const 1))
          (then
            (local.set $k (i32.const 1))
            (block $found
              (loop $try
                (br_if $found (i32.gt_s (local.get $k) (i32.const 12)))
                (if (f64.ge (local.get $value)
                      (call $power (local.get $fb) (i32.mul (local.get $ed) (local.get $k))))
                  (then (local.set $idx (local.get $k))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $try)))
            (local.set $value (f64.div (local.get $value)
              (call $power (local.get $fb) (i32.mul (local.get $ed) (local.get $idx)))))))))
    ;; the text
    (if (local.get $sign) (then (call $putc (local.get $sign))))
    (if (i32.ge_s (local.get $digits) (i32.const 0))
      (then (local.set $flen (call $fixed (local.get $value) (local.get $digits))))
      (else
        (local.set $flen (call $fixed (local.get $value) (i32.const 3)))
        (block $z (loop $zeros
          (br_if $z (i32.eqz (local.get $flen)))
          (br_if $z (i32.ne (i32.load8_u (i32.add (i32.const 255) (local.get $flen))) (i32.const 48)))
          (local.set $flen (i32.sub (local.get $flen) (i32.const 1)))
          (br $zeros)))
        (block $z2 (loop $dots
          (br_if $z2 (i32.eqz (local.get $flen)))
          (br_if $z2 (i32.ne (i32.load8_u (i32.add (i32.const 255) (local.get $flen))) (i32.const 46)))
          (local.set $flen (i32.sub (local.get $flen) (i32.const 1)))
          (br $dots)))))
    (call $put_str (i32.const 256) (local.get $flen))
    (call $put_str
      (i32.add (i32.const 513) (i32.shl (local.get $idx) (i32.const 3)))
      (i32.load8_u (i32.add (i32.const 512) (i32.shl (local.get $idx) (i32.const 3)))))
    (if (i32.eq (local.get $base) (i32.const 2)) (then (call $putc (i32.const 105)))))

  ;; one output line: the arguments as given, then the result. $digits -1 and $base 0: not given
  (func $run (param $ptr i32) (param $len i32) (param $digits i32) (param $base i32)
    (call $put_str (local.get $ptr) (local.get $len))
    (if (i32.or (i32.ge_s (local.get $digits) (i32.const 0)) (i32.ne (local.get $base) (i32.const 0)))
      (then
        (if (i32.ge_s (local.get $digits) (i32.const 0))
          (then
            (call $putc (i32.const 32))
            (call $put_int (local.get $digits)))
          (else (call $put_str (i32.const 700) (i32.const 5))))))
    (if (i32.ne (local.get $base) (i32.const 0))
      (then
        (call $putc (i32.const 32))
        (call $put_int (local.get $base))))
    (call $put_str (i32.const 720) (i32.const 3))
    (call $suffize (local.get $ptr) (local.get $len) (local.get $digits)
      (select (i32.const 10) (local.get $base) (i32.eqz (local.get $base))))
    (call $putc (i32.const 10)))

  (data (i32.const 720) " : ")

  (func (export "_start")
    (call $run (i32.const 2048) (i32.const 10) (i32.const -1) (i32.const 0))
    (call $run (i32.const 2058) (i32.const 28) (i32.const 3) (i32.const 0))
    (call $run (i32.const 2086) (i32.const 8) (i32.const 0) (i32.const 0))
    (call $run (i32.const 2094) (i32.const 10) (i32.const 1) (i32.const 0))
    (call $run (i32.const 2104) (i32.const 19) (i32.const 2) (i32.const 0))
    (call $run (i32.const 2123) (i32.const 19) (i32.const 2) (i32.const 10))
    (call $run (i32.const 2142) (i32.const 19) (i32.const 5) (i32.const 2))
    (call $run (i32.const 2161) (i32.const 23) (i32.const 0) (i32.const 10))
    (call $run (i32.const 2184) (i32.const 9) (i32.const -1) (i32.const 2))
    (call $run (i32.const 2193) (i32.const 7) (i32.const -1) (i32.const 0))
    (call $flush)))
