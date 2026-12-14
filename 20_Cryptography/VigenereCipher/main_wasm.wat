;; Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024     the 72-byte plain text    1200  the 14-byte key
  ;;   1300     "Encrypted: "             1320  "Decrypted: "
  ;;   2048     encrypted letters         3072  decrypted letters
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!")
  (data (i32.const 1200) "VIGENERECIPHER")
  (data (i32.const 1300) "Encrypted: ")
  (data (i32.const 1320) "Decrypted: ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; copy len bytes from ptr to the output buffer
  (func $put_mem (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  ;; Vigenere over the letters of src only: upper-cased, everything else discarded.
  ;; $sign is 1 to encrypt and -1 to decrypt. Returns the number of letters written to dst.
  (func $vigenere (param $src i32) (param $len i32) (param $dst i32) (param $sign i32) (result i32)
    (local $i i32) (local $j i32) (local $n i32) (local $c i32) (local $k i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        ;; lower case to upper case
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
          (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
        ;; skip anything that is not A-Z
        (if (i32.or (i32.lt_u (local.get $c) (i32.const 65)) (i32.gt_u (local.get $c) (i32.const 90)))
          (then (br $next)))
        (local.set $k (i32.sub (i32.load8_u (i32.add (i32.const 1200) (local.get $j))) (i32.const 65)))
        ;; (c - 'A' + sign * k + 26) % 26 + 'A'
        (i32.store8 (i32.add (local.get $dst) (local.get $n))
          (i32.add
            (i32.rem_u
              (i32.add
                (i32.add (i32.sub (local.get $c) (i32.const 65)) (i32.mul (local.get $sign) (local.get $k)))
                (i32.const 26))
              (i32.const 26))
            (i32.const 65)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (local.set $j (i32.rem_u (i32.add (local.get $j) (i32.const 1)) (i32.const 14)))
        (br $next)))
    (local.get $n))

  (func (export "_start") (local $n i32)
    (call $put_mem (i32.const 1024) (i32.const 72))
    (call $putc (i32.const 10))
    (local.set $n (call $vigenere (i32.const 1024) (i32.const 72) (i32.const 2048) (i32.const 1)))
    (call $put_mem (i32.const 1300) (i32.const 11))
    (call $put_mem (i32.const 2048) (local.get $n))
    (call $putc (i32.const 10))
    (local.set $n (call $vigenere (i32.const 2048) (local.get $n) (i32.const 3072) (i32.const -1)))
    (call $put_mem (i32.const 1320) (i32.const 11))
    (call $put_mem (i32.const 3072) (local.get $n))
    (call $putc (i32.const 10))
    (call $flush)))
