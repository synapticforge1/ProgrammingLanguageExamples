;; Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; sum of the digits of |num| in the given base
  (func $sum_digits (param $num i32) (param $base i32) (result i32) (local $sum i32)
    (if (i32.lt_s (local.get $num) (i32.const 0))
      (then (local.set $num (i32.sub (i32.const 0) (local.get $num)))))
    (block $done
      (loop $next
        (br_if $done (i32.lt_u (local.get $num) (local.get $base)))
        (local.set $sum (i32.add (local.get $sum) (i32.rem_u (local.get $num) (local.get $base))))
        (local.set $num (i32.div_u (local.get $num) (local.get $base)))
        (br $next)))
    (i32.add (local.get $sum) (local.get $num)))

  (func $line (param $num i32) (param $base i32)
    (call $put_int (call $sum_digits (local.get $num) (local.get $base)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $line (i32.const 1) (i32.const 10))
    (call $line (i32.const 12345) (i32.const 10))
    (call $line (i32.const -123045) (i32.const 10))
    (call $line (i32.const 0xfe) (i32.const 16))
    (call $line (i32.const 0xf0e) (i32.const 16))
    (call $flush))
)
