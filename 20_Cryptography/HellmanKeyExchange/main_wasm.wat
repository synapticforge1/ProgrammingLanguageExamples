;; Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
;; Transliterated from main_c.c. WebAssembly text format using WASI for output; the numbers are small, so i64 arithmetic is enough.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..47 scratch for digits, 64.. messages
  (data (i32.const 64) "Alice's Secret: ")   ;; 16 bytes
  (data (i32.const 96) "Bob's Secret: ")     ;; 14 bytes

  (func $mod_pow (param $base i64) (param $exp i64) (param $mod i64) (result i64)
    (local $res i64)
    (local.set $res (i64.const 1))
    (local.set $base (i64.rem_u (local.get $base) (local.get $mod)))
    (block $done
      (loop $again
        (br_if $done (i64.eqz (local.get $exp)))
        (if (i64.eq (i64.and (local.get $exp) (i64.const 1)) (i64.const 1))
          (then (local.set $res (i64.rem_u (i64.mul (local.get $res) (local.get $base)) (local.get $mod)))))
        (local.set $base (i64.rem_u (i64.mul (local.get $base) (local.get $base)) (local.get $mod)))
        (local.set $exp (i64.shr_u (local.get $exp) (i64.const 1)))
        (br $again)))
    (local.get $res))

  ;; write len bytes at ptr to stdout
  (func $write (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; print a non-negative number in decimal, then a newline
  (func $put_int_nl (param $n i64)
    (local $pos i32)
    (local.set $pos (i32.const 47))
    (i32.store8 (local.get $pos) (i32.const 10))
    (loop $digits
      (local.set $pos (i32.sub (local.get $pos) (i32.const 1)))
      (i32.store8 (local.get $pos)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10)))))
      (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $n) (i64.const 0))))
    (call $write (local.get $pos) (i32.sub (i32.const 48) (local.get $pos))))

  (func (export "_start")
    (local $p i64) (local $g i64) (local $a_private i64) (local $a_public i64)
    (local $b_private i64) (local $b_public i64)
    (local.set $p (i64.const 23))
    (local.set $g (i64.const 5))
    (local.set $a_private (i64.const 6))
    (local.set $a_public (call $mod_pow (local.get $g) (local.get $a_private) (local.get $p)))
    (local.set $b_private (i64.const 15))
    (local.set $b_public (call $mod_pow (local.get $g) (local.get $b_private) (local.get $p)))
    (call $write (i32.const 64) (i32.const 16))
    (call $put_int_nl (call $mod_pow (local.get $b_public) (local.get $a_private) (local.get $p)))
    (call $write (i32.const 96) (i32.const 14))
    (call $put_int_nl (call $mod_pow (local.get $a_public) (local.get $b_private) (local.get $p)))))
