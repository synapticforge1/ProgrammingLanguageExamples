;; Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   256..767  the parsed numbers (f64 x 64)
  ;;   1024..   the input lines, each ended by '\n', the list ended by a 0 byte
  ;;   2048..   the eight bar characters (3 UTF-8 bytes each)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n (mut i32) (i32.const 0))

  (data (i32.const 1024)
    "0 0 1 1\n"
    " 0 1 19 20\n"
    " 0 999 4000 4999 7000 7999\n"
    "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1\n"
    "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 \n"
    "\00")
  ;; U+2581 .. U+2588
  (data (i32.const 2048)
    "\e2\96\81" "\e2\96\82" "\e2\96\83" "\e2\96\84" "\e2\96\85" "\e2\96\86" "\e2\96\87" "\e2\96\88")
  (data (i32.const 2100) "\nNumbers: ")
  (data (i32.const 2120) "  min: ")
  (data (i32.const 2130) "; max: ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $len i32) (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $len)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; print v (0 <= v < 2^32) with at least $width digits, zero padded
  (func $put_uint (param $v i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $width (i32.sub (local.get $width) (i32.const 1)))
      (br_if $digits (i32.or (i32.ne (local.get $v) (i32.const 0))
                             (i32.gt_s (local.get $width) (i32.const 0)))))
    (call $put_mem (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; print a non-negative f64 with six decimals
  (func $put_f6 (param $v f64) (local $ip i32) (local $fr i32)
    (local.set $ip (i32.trunc_f64_u (local.get $v)))
    (local.set $fr (i32.trunc_f64_u
      (f64.nearest (f64.mul (f64.sub (local.get $v) (f64.convert_i32_u (local.get $ip)))
                            (f64.const 1000000)))))
    (call $put_uint (local.get $ip) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_uint (local.get $fr) (i32.const 6)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- parse the numbers in [start, end) into the array, set $n ----
  (func $parse (param $p i32) (param $end i32)
    (local $c i32) (local $v f64) (local $fd f64) (local $div f64)
    (global.set $n (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $c (i32.load8_u (local.get $p)))
        (if (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 44)))
          (then
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $next)))
        ;; a token: digits, optionally '.' and digits
        (local.set $v (f64.const 0))
        (block $intdone
          (loop $intloop
            (br_if $intdone (i32.ge_u (local.get $p) (local.get $end)))
            (local.set $c (i32.load8_u (local.get $p)))
            (br_if $intdone (i32.or (i32.lt_u (local.get $c) (i32.const 48)) (i32.gt_u (local.get $c) (i32.const 57))))
            (local.set $v (f64.add (f64.mul (local.get $v) (f64.const 10))
                                   (f64.convert_i32_u (i32.sub (local.get $c) (i32.const 48)))))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $intloop)))
        (if (i32.and (i32.lt_u (local.get $p) (local.get $end))
                     (i32.eq (i32.load8_u (local.get $p)) (i32.const 46)))
          (then
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (local.set $fd (f64.const 0))
            (local.set $div (f64.const 1))
            (block $fracdone
              (loop $fracloop
                (br_if $fracdone (i32.ge_u (local.get $p) (local.get $end)))
                (local.set $c (i32.load8_u (local.get $p)))
                (br_if $fracdone (i32.or (i32.lt_u (local.get $c) (i32.const 48)) (i32.gt_u (local.get $c) (i32.const 57))))
                (local.set $fd (f64.add (f64.mul (local.get $fd) (f64.const 10))
                                        (f64.convert_i32_u (i32.sub (local.get $c) (i32.const 48)))))
                (local.set $div (f64.mul (local.get $div) (f64.const 10)))
                (local.set $p (i32.add (local.get $p) (i32.const 1)))
                (br $fracloop)))
            (local.set $v (f64.add (local.get $v) (f64.div (local.get $fd) (local.get $div))))))
        (f64.store (i32.add (i32.const 256) (i32.shl (global.get $n) (i32.const 3))) (local.get $v))
        (global.set $n (i32.add (global.get $n) (i32.const 1)))
        (br $next))))

  (func $num (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 3)))))

  ;; ---- one input line [start, end) ----
  (func $sparkline (param $start i32) (param $end i32)
    (local $i i32) (local $mn f64) (local $mx f64) (local $v f64) (local $k i32)
    (call $parse (local.get $start) (local.get $end))
    (local.set $mn (call $num (i32.const 0)))
    (local.set $mx (local.get $mn))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $v (call $num (local.get $i)))
        (local.set $mn (f64.min (local.get $mn) (local.get $v)))
        (local.set $mx (f64.max (local.get $mx) (local.get $v)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_mem (i32.const 2100) (i32.const 10))
    (call $put_mem (local.get $start) (i32.sub (local.get $end) (local.get $start)))
    (call $putc (i32.const 10))
    (call $put_mem (i32.const 2120) (i32.const 7))
    (call $put_f6 (local.get $mn))
    (call $put_mem (i32.const 2130) (i32.const 7))
    (call $put_f6 (local.get $mx))
    (call $putc (i32.const 10))
    (call $putc (i32.const 32))
    (call $putc (i32.const 32))
    (local.set $i (i32.const 0))
    (block $done2
      (loop $bars
        (br_if $done2 (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $k (i32.trunc_f64_s
          (f64.mul (f64.div (f64.sub (call $num (local.get $i)) (local.get $mn))
                            (f64.sub (local.get $mx) (local.get $mn)))
                   (f64.const 8))))
        (if (i32.gt_s (local.get $k) (i32.const 7)) (then (local.set $k (i32.const 7))))
        (call $put_mem
          (i32.add (i32.const 2048) (i32.mul (local.get $k) (i32.const 3)))
          (i32.const 3))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $bars)))
    (call $putc (i32.const 10)))

  (func $main (export "_start") (local $p i32) (local $s i32)
    (local.set $p (i32.const 1024))
    (block $done
      (loop $lines
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $s (local.get $p))
        (block $eol
          (loop $scan
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $scan)))
        (call $sparkline (local.get $s) (local.get $p))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $lines)))
    (call $flush))
)
