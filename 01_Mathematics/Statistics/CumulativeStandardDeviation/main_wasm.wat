;; Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; A function that takes one number at a time and keeps its state in three globals.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the values (i32)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; 2, 4, 4, 4, 5, 5, 7, 9
  (data (i32.const 1024) "\02\00\00\00\04\00\00\00\04\00\00\00\04\00\00\00\05\00\00\00\05\00\00\00\07\00\00\00\09\00\00\00")

  ;; ---- the running standard deviation ----
  (global $sum (mut f64) (f64.const 0))
  (global $sum2 (mut f64) (f64.const 0))
  (global $n (mut f64) (f64.const 0))

  ;; sqrt(sum2 / n - (sum * sum) / (n * n))
  (func $calculate (param $x f64) (result f64)
    (global.set $sum (f64.add (global.get $sum) (local.get $x)))
    (global.set $sum2 (f64.add (global.get $sum2) (f64.mul (local.get $x) (local.get $x))))
    (global.set $n (f64.add (global.get $n) (f64.const 1)))
    (f64.sqrt
      (f64.sub
        (f64.div (global.get $sum2) (global.get $n))
        (f64.div (f64.mul (global.get $sum) (global.get $sum)) (f64.mul (global.get $n) (global.get $n))))))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_u64 (param $v i64) (local $p i32)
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

  ;; x (0, or 0.1 <= x < 1e13) with 14 significant digits (D74), without trailing zeros but with at least one decimal, like
  ;; Python's repr: scale by 10^k until the value has 14 digits before the point, round that (an exact tie goes to the even
  ;; digit, as f64.nearest does), then print the whole part and the k decimals. 0 prints as "0.0".
  (func $put_g14 (param $x f64)
    (local $s f64) (local $q i64) (local $div i64) (local $frac i64)
    (local.set $s (f64.const 1))
    (local.set $div (i64.const 1))
    (if (f64.gt (local.get $x) (f64.const 0))
      (then
        (loop $up
          (if (f64.lt (f64.mul (local.get $x) (local.get $s)) (f64.const 1e13))
            (then
              (local.set $s (f64.mul (local.get $s) (f64.const 10)))
              (local.set $div (i64.mul (local.get $div) (i64.const 10)))
              (br $up))))))
    (local.set $q (i64.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (local.get $s)))))
    (call $put_u64 (i64.div_u (local.get $q) (local.get $div)))
    (call $putc (i32.const 46)) ;; '.'
    (local.set $frac (i64.rem_u (local.get $q) (local.get $div)))
    (loop $decimals
      ;; the next decimal is frac / (div / 10); stop when nothing but zeros is left
      (local.set $frac (i64.mul (local.get $frac) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $frac) (local.get $div)))))
      (local.set $frac (i64.rem_u (local.get $frac) (local.get $div)))
      (br_if $decimals (i64.ne (local.get $frac) (i64.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start") (local $i i32) (local $value i32)
    (loop $next
      (local.set $value (i32.load (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 4)))))
      (call $put_u64 (i64.extend_i32_u (local.get $value)))
      (call $putc (i32.const 44)) (call $putc (i32.const 32)) ;; ", "
      (call $put_g14 (call $calculate (f64.convert_i32_u (local.get $value))))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 8))))
    (call $flush))
)
