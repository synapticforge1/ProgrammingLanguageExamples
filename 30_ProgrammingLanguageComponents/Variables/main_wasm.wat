;; Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch, 1024.. strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  ;; variables (module globals)
  (global $example1 (mut i32) (i32.const 0))
  (global $example2 (mut f64) (f64.const 0))
  (global $example3 (mut i32) (i32.const 0))
  (global $example4 (mut i32) (i32.const 0))      ;; address of a string; its length is the byte before
  (global $example1_text (mut i32) (i32.const 0))

  ;; length-prefixed strings
  (data (i32.const 1024) "\05hello")
  (data (i32.const 1040) "\07goodbye")
  (data (i32.const 1056) "\04True")
  (data (i32.const 1072) "\05False")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $s i32) (local $n i32) (local $i i32)
    (local.set $n (i32.load8_u (local.get $s)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (i32.add (local.get $s) (i32.const 1)) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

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

  ;; prints a non-negative double with one decimal (rounded)
  (func $put_f1 (param $v f64) (local $t i32)
    (local.set $t (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 10)))))
    (call $put_int (i32.div_u (local.get $t) (i32.const 10)))
    (call $putc (i32.const 46))
    (call $put_int (i32.rem_u (local.get $t) (i32.const 10))))

  (func $put_tail
    (call $putc (i32.const 32))
    (call $put_f1 (global.get $example2))
    (call $putc (i32.const 32))
    (if (global.get $example3)
      (then (call $put_str (i32.const 1056)))
      (else (call $put_str (i32.const 1072))))
    (call $putc (i32.const 32))
    (call $put_str (global.get $example4))
    (call $putc (i32.const 10)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start")
    (global.set $example1 (i32.const 3))
    (global.set $example2 (f64.const 3.0))
    (global.set $example3 (i32.const 1))
    (global.set $example4 (i32.const 1024))
    (call $put_int (global.get $example1))
    (call $put_tail)

    (global.set $example1_text (i32.const 1040))
    (call $put_str (global.get $example1_text))
    (call $put_tail)
    (call $flush)))
