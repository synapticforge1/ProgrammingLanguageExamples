;; Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no nested functions: $actual_fib is a separate function only $fib calls.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 digit scratch, 1024.. strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 1024) "Fib(")
  (data (i32.const 1032) ") = ")
  (data (i32.const 1040) "None")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (loop $l
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (local.get $len)))))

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

  (func $actual_fib (param $n i32) (result i32)
    (if (result i32) (i32.lt_s (local.get $n) (i32.const 2))
      (then (local.get $n))
      (else
        (i32.add
          (call $actual_fib (i32.sub (local.get $n) (i32.const 1)))
          (call $actual_fib (i32.sub (local.get $n) (i32.const 2)))))))

  ;; prints "Fib(n) = value" or "Fib(n) = None"
  (func $show (param $n i32)
    (call $put_str (i32.const 1024) (i32.const 4))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 1032) (i32.const 4))
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then (call $put_str (i32.const 1040) (i32.const 4)))
      (else (call $put_int (call $actual_fib (local.get $n)))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const -1))
    (call $show (i32.const 0))
    (call $show (i32.const 1))
    (call $show (i32.const 2))
    (call $show (i32.const 3))
    (call $show (i32.const 4))
    (call $show (i32.const 5))
    (call $show (i32.const 10))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
