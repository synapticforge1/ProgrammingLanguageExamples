;; Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md. A WebAssembly function can return two values (multi-value).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 0) "33 + 12 = ")
  (data (i32.const 16) "33 - 12 = ")
  ;; iovec at 64, output buffer at 128
  (global $len (mut i32) (i32.const 0))

  (func $addsub (param $x i32) (param $y i32) (result i32 i32)
    (i32.add (local.get $x) (local.get $y))
    (i32.sub (local.get $x) (local.get $y)))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 128) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $put_str (param $off i32)
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (i32.const 10)))
        (call $putc (i32.load8_u (i32.add (local.get $off) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; prints a non-negative number below 100
  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $n) (i32.const 10))))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 64) (i32.const 128))
    (i32.store (i32.const 68) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 64) (i32.const 1) (i32.const 72))))

  (func $main (export "_start")
    (local $sum i32) (local $diff i32)
    (call $addsub (i32.const 33) (i32.const 12))
    (local.set $diff)
    (local.set $sum)
    (call $put_str (i32.const 0))
    (call $put_int (local.get $sum))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 16))
    (call $put_int (local.get $diff))
    (call $putc (i32.const 10))
    (call $flush)))
