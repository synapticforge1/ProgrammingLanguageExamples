;; Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
;; Transliterated from main_ts.ts (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WAT cannot print a float's shortest form, so both loops print the decimal text from the data segment; the first uses
;; f64 constants for the value, the second reads the text with a small parser (digits as an integer divided by a power of ten).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the three NUL-terminated decimal strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; "0.9054054" at 1024, "0.518518" at 1040, "0.75" at 1056
  (data (i32.const 1024) "0.9054054\00")
  (data (i32.const 1040) "0.518518\00")
  (data (i32.const 1056) "0.75\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32)
    (loop $next
      (if (i32.load8_u (local.get $p))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next)))))

  (func $put_i64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- "0.9054054" -> 0.9054054 (the integer of all digits over 10^(digits after the point): a correctly rounded division)
  (func $parse (param $p i32) (result f64)
    (local $n f64) (local $scale f64) (local $after i32) (local $c i32)
    (local.set $scale (f64.const 1))
    (loop $next
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then
          (if (i32.eq (local.get $c) (i32.const 46))
            (then (local.set $after (i32.const 1)))
            (else
              (local.set $n (f64.add (f64.mul (local.get $n) (f64.const 10))
                (f64.convert_i32_u (i32.sub (local.get $c) (i32.const 48)))))
              (if (local.get $after)
                (then (local.set $scale (f64.mul (local.get $scale) (f64.const 10)))))))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next))))
    (f64.div (local.get $n) (local.get $scale)))

  ;; ---- the algorithm (a do-while, tolerance 0) ----
  (func $to_fraction (param $x f64)
    (local $h1 f64) (local $h2 f64) (local $k1 f64) (local $k2 f64)
    (local $b f64) (local $a f64) (local $aux f64)
    (local.set $h1 (f64.const 1))
    (local.set $k2 (f64.const 1))
    (local.set $b (local.get $x))
    (loop $again
      (local.set $a (f64.floor (local.get $b)))
      (local.set $aux (local.get $h1))
      (local.set $h1 (f64.add (f64.mul (local.get $a) (local.get $h1)) (local.get $h2)))
      (local.set $h2 (local.get $aux))
      (local.set $aux (local.get $k1))
      (local.set $k1 (f64.add (f64.mul (local.get $a) (local.get $k1)) (local.get $k2)))
      (local.set $k2 (local.get $aux))
      (local.set $b (f64.div (f64.const 1) (f64.sub (local.get $b) (local.get $a))))
      (br_if $again
        (f64.gt
          (f64.abs (f64.sub (local.get $x) (f64.div (local.get $h1) (local.get $k1))))
          (f64.mul (local.get $x) (f64.const 0)))))
    (call $put_i64 (i64.trunc_f64_s (f64.nearest (local.get $h1))))
    (call $putc (i32.const 47)) ;; '/'
    (call $put_i64 (i64.trunc_f64_s (f64.nearest (local.get $k1)))))

  (func $line (param $label i32) (param $x f64)
    (call $put_str (local.get $label))
    (call $putc (i32.const 32))
    (call $to_fraction (local.get $x))
    (call $putc (i32.const 10)))

  (func $main (export "_start")
    (call $line (i32.const 1024) (f64.const 0.9054054))
    (call $line (i32.const 1040) (f64.const 0.518518))
    (call $line (i32.const 1056) (f64.const 0.75))
    (call $line (i32.const 1024) (call $parse (i32.const 1024)))
    (call $line (i32.const 1040) (call $parse (i32.const 1040)))
    (call $line (i32.const 1056) (call $parse (i32.const 1056)))
    (call $flush))
)
