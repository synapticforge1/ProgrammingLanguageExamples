;; Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution; SHA-1 written by hand, one 64-byte block because the message is under 56 bytes). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   2048..   the message (22 bytes)  2112..2175  the padded block
  ;;   3072..   message schedule W[0..79] (i32 each)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $msg_len i32 (i32.const 22))

  (data (i32.const 2048) "Ars longa, vita brevis")
  (data (i32.const 3000) "0123456789abcdef")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print a 32-bit value as 8 lowercase hex digits
  (func $put_hex32 (param $v i32) (local $s i32)
    (local.set $s (i32.const 28))
    (loop $next
      (call $putc (i32.load8_u (i32.add (i32.const 3000)
        (i32.and (i32.shr_u (local.get $v) (local.get $s)) (i32.const 15)))))
      (local.set $s (i32.sub (local.get $s) (i32.const 4)))
      (br_if $next (i32.ge_s (local.get $s) (i32.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $w_get (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 3072) (i32.shl (local.get $i) (i32.const 2)))))

  (func $_start
    (local $i i32) (local $t i32) (local $f i32) (local $k i32)
    (local $a i32) (local $b i32) (local $c i32) (local $d i32) (local $e i32)
    (local $h0 i32) (local $h1 i32) (local $h2 i32) (local $h3 i32) (local $h4 i32)
    (local $p i32)

    ;; pad: copy message, 0x80, zeros (memory starts zeroed), bit length big-endian in the last 8 bytes
    (loop $copy
      (i32.store8 (i32.add (i32.const 2112) (local.get $i))
        (i32.load8_u (i32.add (i32.const 2048) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $copy (i32.lt_u (local.get $i) (global.get $msg_len))))
    (i32.store8 (i32.add (i32.const 2112) (global.get $msg_len)) (i32.const 0x80))
    (i32.store8 (i32.const 2175) (i32.shl (global.get $msg_len) (i32.const 3)))

    (local.set $h0 (i32.const 0x67452301))
    (local.set $h1 (i32.const 0xefcdab89))
    (local.set $h2 (i32.const 0x98badcfe))
    (local.set $h3 (i32.const 0x10325476))
    (local.set $h4 (i32.const 0xc3d2e1f0))

    ;; W[0..15] big-endian words
    (local.set $i (i32.const 0))
    (loop $load
      (local.set $p (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2))))
      (i32.store (i32.add (i32.const 3072) (i32.shl (local.get $i) (i32.const 2)))
        (i32.or
          (i32.or
            (i32.shl (i32.load8_u (local.get $p)) (i32.const 24))
            (i32.shl (i32.load8_u (i32.add (local.get $p) (i32.const 1))) (i32.const 16)))
          (i32.or
            (i32.shl (i32.load8_u (i32.add (local.get $p) (i32.const 2))) (i32.const 8))
            (i32.load8_u (i32.add (local.get $p) (i32.const 3))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $load (i32.lt_u (local.get $i) (i32.const 16))))

    ;; W[16..79]
    (local.set $i (i32.const 16))
    (loop $ext
      (i32.store (i32.add (i32.const 3072) (i32.shl (local.get $i) (i32.const 2)))
        (i32.rotl
          (i32.xor
            (i32.xor (call $w_get (i32.sub (local.get $i) (i32.const 3)))
                     (call $w_get (i32.sub (local.get $i) (i32.const 8))))
            (i32.xor (call $w_get (i32.sub (local.get $i) (i32.const 14)))
                     (call $w_get (i32.sub (local.get $i) (i32.const 16)))))
          (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ext (i32.lt_u (local.get $i) (i32.const 80))))

    (local.set $a (local.get $h0)) (local.set $b (local.get $h1))
    (local.set $c (local.get $h2)) (local.set $d (local.get $h3))
    (local.set $e (local.get $h4))

    (local.set $t (i32.const 0))
    (loop $round
      (if (i32.lt_u (local.get $t) (i32.const 20))
        (then
          (local.set $f (i32.or (i32.and (local.get $b) (local.get $c))
                                (i32.and (i32.xor (local.get $b) (i32.const -1)) (local.get $d))))
          (local.set $k (i32.const 0x5a827999)))
        (else (if (i32.lt_u (local.get $t) (i32.const 40))
          (then
            (local.set $f (i32.xor (i32.xor (local.get $b) (local.get $c)) (local.get $d)))
            (local.set $k (i32.const 0x6ed9eba1)))
          (else (if (i32.lt_u (local.get $t) (i32.const 60))
            (then
              (local.set $f (i32.or (i32.or (i32.and (local.get $b) (local.get $c))
                                            (i32.and (local.get $b) (local.get $d)))
                                    (i32.and (local.get $c) (local.get $d))))
              (local.set $k (i32.const 0x8f1bbcdc)))
            (else
              (local.set $f (i32.xor (i32.xor (local.get $b) (local.get $c)) (local.get $d)))
              (local.set $k (i32.const 0xca62c1d6))))))))
      (local.set $p
        (i32.add (i32.add (i32.add (i32.rotl (local.get $a) (i32.const 5)) (local.get $f))
                          (i32.add (local.get $e) (local.get $k)))
                 (call $w_get (local.get $t))))
      (local.set $e (local.get $d))
      (local.set $d (local.get $c))
      (local.set $c (i32.rotl (local.get $b) (i32.const 30)))
      (local.set $b (local.get $a))
      (local.set $a (local.get $p))
      (local.set $t (i32.add (local.get $t) (i32.const 1)))
      (br_if $round (i32.lt_u (local.get $t) (i32.const 80))))

    (local.set $h0 (i32.add (local.get $h0) (local.get $a)))
    (local.set $h1 (i32.add (local.get $h1) (local.get $b)))
    (local.set $h2 (i32.add (local.get $h2) (local.get $c)))
    (local.set $h3 (i32.add (local.get $h3) (local.get $d)))
    (local.set $h4 (i32.add (local.get $h4) (local.get $e)))

    (call $put_hex32 (local.get $h0))
    (call $put_hex32 (local.get $h1))
    (call $put_hex32 (local.get $h2))
    (call $put_hex32 (local.get $h3))
    (call $put_hex32 (local.get $h4))
    (call $putc (i32.const 10))
    (call $flush))

  (export "_start" (func $_start))
)
