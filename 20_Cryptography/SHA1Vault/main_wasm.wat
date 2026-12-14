;; Original example from this collection (not a Rosetta Code task): SHA1Vault
;; Transliterated from main_c.c. WebAssembly text format using WASI for output; SHA-1 is hand-written (one block per message). Run: wasmtime run main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write     8..11  bytes-written result
  ;;   1024..1087 the 64-byte SHA-1 block   2048..2367 the schedule w[0..79]
  ;;   2400..2419 the mask (SHA-1 of the key)
  ;;   2432  message "Default Secret Message" (22 bytes)   2464  key "standard-key" (12 bytes)
  ;;   2500  encrypted bytes   2560  decrypted bytes
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 2432) "Default Secret Message")
  (data (i32.const 2464) "standard-key")
  (data (i32.const 2600) "Message:   ")
  (data (i32.const 2620) "Encrypted: ")
  (data (i32.const 2640) "Decrypted: ")
  (data (i32.const 2660) "0123456789abcdef")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; put $n bytes starting at $p
  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_hex (param $p i32) (param $n i32) (local $i i32) (local $b i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $b (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (call $putc (i32.load8_u (i32.add (i32.const 2660) (i32.shr_u (local.get $b) (i32.const 4)))))
        (call $putc (i32.load8_u (i32.add (i32.const 2660) (i32.and (local.get $b) (i32.const 15)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $w (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))

  ;; SHA-1 of the $len bytes at $src ($len < 56, a single block); the 20 digest bytes go to 2400.
  (func $sha1 (param $src i32) (param $len i32)
    (local $i i32) (local $o i32) (local $a i32) (local $b i32) (local $c i32) (local $d i32) (local $e i32)
    (local $f i32) (local $k i32) (local $t i32)
    ;; build the padded block at 1024
    (local.set $i (i32.const 0))
    (loop $zero
      (i32.store8 (i32.add (i32.const 1024) (local.get $i)) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $zero (i32.lt_u (local.get $i) (i32.const 64))))
    (local.set $i (i32.const 0))
    (block $cd
      (loop $copy
        (br_if $cd (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (i32.add (i32.const 1024) (local.get $i)) (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (i32.store8 (i32.add (i32.const 1024) (local.get $len)) (i32.const 128))
    (i32.store8 (i32.const 1087) (i32.shl (local.get $len) (i32.const 3)))
    ;; w[0..15] big-endian
    (local.set $i (i32.const 0))
    (loop $ld
      (local.set $o (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))))
      (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))
        (i32.or
          (i32.or (i32.shl (i32.load8_u (local.get $o)) (i32.const 24))
                  (i32.shl (i32.load8_u (i32.add (local.get $o) (i32.const 1))) (i32.const 16)))
          (i32.or (i32.shl (i32.load8_u (i32.add (local.get $o) (i32.const 2))) (i32.const 8))
                  (i32.load8_u (i32.add (local.get $o) (i32.const 3))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ld (i32.lt_u (local.get $i) (i32.const 16))))
    ;; w[16..79]
    (loop $ex
      (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))
        (i32.rotl
          (i32.xor
            (i32.xor (call $w (i32.sub (local.get $i) (i32.const 3))) (call $w (i32.sub (local.get $i) (i32.const 8))))
            (i32.xor (call $w (i32.sub (local.get $i) (i32.const 14))) (call $w (i32.sub (local.get $i) (i32.const 16)))))
          (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ex (i32.lt_u (local.get $i) (i32.const 80))))
    (local.set $a (i32.const 0x67452301))
    (local.set $b (i32.const 0xEFCDAB89))
    (local.set $c (i32.const 0x98BADCFE))
    (local.set $d (i32.const 0x10325476))
    (local.set $e (i32.const 0xC3D2E1F0))
    (local.set $i (i32.const 0))
    (loop $round
      (if (i32.lt_u (local.get $i) (i32.const 20))
        (then
          (local.set $f (i32.or (i32.and (local.get $b) (local.get $c))
                                 (i32.and (i32.xor (local.get $b) (i32.const -1)) (local.get $d))))
          (local.set $k (i32.const 0x5A827999)))
        (else (if (i32.lt_u (local.get $i) (i32.const 40))
          (then
            (local.set $f (i32.xor (i32.xor (local.get $b) (local.get $c)) (local.get $d)))
            (local.set $k (i32.const 0x6ED9EBA1)))
          (else (if (i32.lt_u (local.get $i) (i32.const 60))
            (then
              (local.set $f (i32.or (i32.or (i32.and (local.get $b) (local.get $c))
                                             (i32.and (local.get $b) (local.get $d)))
                                     (i32.and (local.get $c) (local.get $d))))
              (local.set $k (i32.const 0x8F1BBCDC)))
            (else
              (local.set $f (i32.xor (i32.xor (local.get $b) (local.get $c)) (local.get $d)))
              (local.set $k (i32.const 0xCA62C1D6))))))))
      (local.set $t (i32.add (i32.add (i32.add (i32.rotl (local.get $a) (i32.const 5)) (local.get $f))
                                       (i32.add (local.get $e) (local.get $k)))
                              (call $w (local.get $i))))
      (local.set $e (local.get $d))
      (local.set $d (local.get $c))
      (local.set $c (i32.rotl (local.get $b) (i32.const 30)))
      (local.set $b (local.get $a))
      (local.set $a (local.get $t))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $round (i32.lt_u (local.get $i) (i32.const 80))))
    (call $store_be (i32.const 2400) (i32.add (i32.const 0x67452301) (local.get $a)))
    (call $store_be (i32.const 2404) (i32.add (i32.const 0xEFCDAB89) (local.get $b)))
    (call $store_be (i32.const 2408) (i32.add (i32.const 0x98BADCFE) (local.get $c)))
    (call $store_be (i32.const 2412) (i32.add (i32.const 0x10325476) (local.get $d)))
    (call $store_be (i32.const 2416) (i32.add (i32.const 0xC3D2E1F0) (local.get $e))))

  (func $store_be (param $p i32) (param $v i32)
    (i32.store8 (local.get $p) (i32.shr_u (local.get $v) (i32.const 24)))
    (i32.store8 (i32.add (local.get $p) (i32.const 1)) (i32.shr_u (local.get $v) (i32.const 16)))
    (i32.store8 (i32.add (local.get $p) (i32.const 2)) (i32.shr_u (local.get $v) (i32.const 8)))
    (i32.store8 (i32.add (local.get $p) (i32.const 3)) (local.get $v)))

  ;; XOR the $n bytes at $src with the SHA-1 mask of the key (already at 2400), repeating it; result at $dst.
  (func $xor (param $src i32) (param $dst i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
          (i32.xor (i32.load8_u (i32.add (local.get $src) (local.get $i)))
                   (i32.load8_u (i32.add (i32.const 2400) (i32.rem_u (local.get $i) (i32.const 20))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $main (export "_start")
    (call $sha1 (i32.const 2464) (i32.const 12))
    (call $xor (i32.const 2432) (i32.const 2500) (i32.const 22))
    (call $xor (i32.const 2500) (i32.const 2560) (i32.const 22))
    (call $put_str (i32.const 2600) (i32.const 11))
    (call $put_str (i32.const 2432) (i32.const 22))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2620) (i32.const 11))
    (call $put_hex (i32.const 2500) (i32.const 22))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2640) (i32.const 11))
    (call $put_str (i32.const 2560) (i32.const 22))
    (call $putc (i32.const 10))
    (call $flush))
)
