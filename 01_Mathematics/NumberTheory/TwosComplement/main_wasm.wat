;; Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch, 128.. text pieces, 4096.. output buffer
  (data (i32.const 128) "n=")            ;; 128, 2
  (data (i32.const 130) " bits=")        ;; 130, 6
  (data (i32.const 136) " flipped=")     ;; 136, 9
  (data (i32.const 145) " plus_one=")    ;; 145, 10
  (data (i32.const 155) " result=")      ;; 155, 8
  (global $out (mut i32) (i32.const 4096))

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

  ;; unsigned decimal
  (func $put_uint (param $v i32) (local $p i32)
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

  ;; signed decimal (0 - INT_MIN is 2147483648 as an unsigned value)
  (func $put_int (param $v i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (call $put_uint (local.get $v)))

  ;; all 32 bits, most significant first
  (func $put_bits (param $v i32) (local $i i32)
    (local.set $i (i32.const 31))
    (loop $bit
      (call $putc (i32.add (i32.const 48)
        (i32.and (i32.shr_u (local.get $v) (local.get $i)) (i32.const 1))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $bit (i32.ge_s (local.get $i) (i32.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; one output line for n: its bits, the flipped bits, flipped + 1 and that value as a signed number
  (func $line (param $n i32) (local $flipped i32) (local $plus i32)
    (local.set $flipped (i32.xor (local.get $n) (i32.const -1)))
    (local.set $plus (i32.add (local.get $flipped) (i32.const 1)))
    (call $put_str (i32.const 128) (i32.const 2))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 130) (i32.const 6))
    (call $put_bits (local.get $n))
    (call $put_str (i32.const 136) (i32.const 9))
    (call $put_bits (local.get $flipped))
    (call $put_str (i32.const 145) (i32.const 10))
    (call $put_bits (local.get $plus))
    (call $put_str (i32.const 155) (i32.const 8))
    (call $put_int (local.get $plus))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $line (i32.const 0))
    (call $line (i32.const 1))
    (call $line (i32.const -1))
    (call $line (i32.const 42))
    (call $line (i32.const -42))
    (call $line (i32.const 2147483647))
    (call $line (i32.const -2147483648))
    (call $flush))
)
