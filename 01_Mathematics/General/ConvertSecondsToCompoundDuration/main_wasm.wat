;; Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   64.. unit names "wk" "d" "hr" "min" "sec", ", " (104) and " sec = " (112)
  ;;   128..    the five divisors (i32), 160.. (pointer, length) of each unit name
  ;;   256..    the three test values (i32)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 64) "wk")
  (data (i32.const 72) "d")
  (data (i32.const 80) "hr")
  (data (i32.const 88) "min")
  (data (i32.const 96) "sec")
  (data (i32.const 104) ", ")
  (data (i32.const 112) " sec = ")
  ;; 604800, 86400, 3600, 60, 1 as little-endian i32 values
  (data (i32.const 128) "\80\3a\09\00" "\80\51\01\00" "\10\0e\00\00" "\3c\00\00\00" "\01\00\00\00")
  ;; (pointer, length) pairs
  (data (i32.const 160)
    "\40\00\00\00" "\02\00\00\00" "\48\00\00\00" "\01\00\00\00" "\50\00\00\00" "\02\00\00\00"
    "\58\00\00\00" "\03\00\00\00" "\60\00\00\00" "\03\00\00\00")
  ;; 7259, 86400, 6000000
  (data (i32.const 256) "\5b\1c\00\00" "\80\51\01\00" "\80\8d\5b\00")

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

  ;; number of decimal digits of an unsigned value
  (func $digits (param $v i32) (result i32) (local $n i32)
    (local.set $n (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.lt_u (local.get $v) (i32.const 10)))
        (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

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

  ;; right-aligned in 7 columns
  (func $put_int7 (param $v i32) (local $pad i32)
    (local.set $pad (i32.sub (i32.const 7) (call $digits (local.get $v))))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $pad) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
        (br $next)))
    (call $put_int (local.get $v)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the conversion: writes "2 hr, 59 sec" for 7259 ----
  (func $put_duration (param $seconds i32)
    (local $i i32) (local $c i32) (local $value i32) (local $first i32)
    (local.set $first (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 5)))
        (local.set $c (i32.load (i32.add (i32.const 128) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $value (i32.div_u (local.get $seconds) (local.get $c)))
        (local.set $seconds (i32.rem_u (local.get $seconds) (local.get $c)))
        (if (i32.ne (local.get $value) (i32.const 0))
          (then
            (if (i32.eqz (local.get $first))
              (then (call $put_str (i32.const 104) (i32.const 2))))
            (local.set $first (i32.const 0))
            (call $put_int (local.get $value))
            (call $putc (i32.const 32))
            (call $put_str
              (i32.load (i32.add (i32.const 160) (i32.shl (local.get $i) (i32.const 3))))
              (i32.load (i32.add (i32.const 164) (i32.shl (local.get $i) (i32.const 3)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $main (export "_start") (local $i i32) (local $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 3)))
        (local.set $s (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2)))))
        (call $put_int7 (local.get $s))
        (call $put_str (i32.const 112) (i32.const 7))
        (call $put_duration (local.get $s))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $flush))
)
