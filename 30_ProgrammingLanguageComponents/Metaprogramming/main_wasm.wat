;; Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no macros and no way to generate code: a module is fixed when it is assembled, and the text format
;; has no preprocessor. This program emulates a macro by hand: a loop writes the text a macro `times(N)` would expand
;; to (a function per N) and then calls one real function, $times, with the same N to show the value each expansion computes.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 result, 16..63 int scratch, 1024.. strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "(func $times")
  (data (i32.const 1040) " (param i32) (result i32) local.get 0 i32.const ")
  (data (i32.const 1100) " i32.mul)")
  (data (i32.const 1120) "times")
  (data (i32.const 1130) "(7) = ")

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

  ;; the function every "expansion" stands for
  (func $times (param $x i32) (param $n i32) (result i32)
    (i32.mul (local.get $x) (local.get $n)))

  (func $main (export "_start") (local $n i32)
    ;; "expand" times(1) .. times(4): write the text of each generated function
    (local.set $n (i32.const 1))
    (loop $gen
      (call $put_str (i32.const 1024) (i32.const 12))
      (call $put_int (local.get $n))
      (call $put_str (i32.const 1040) (i32.const 48))
      (call $put_int (local.get $n))
      (call $put_str (i32.const 1100) (i32.const 9))
      (call $putc (i32.const 10))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $gen (i32.le_u (local.get $n) (i32.const 4))))
    ;; call the real function once per expansion
    (local.set $n (i32.const 1))
    (loop $call
      (call $put_str (i32.const 1120) (i32.const 5))
      (call $put_int (local.get $n))
      (call $put_str (i32.const 1130) (i32.const 6))
      (call $put_int (call $times (i32.const 7) (local.get $n)))
      (call $putc (i32.const 10))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $call (i32.le_u (local.get $n) (i32.const 4))))
    (call $flush))
)
