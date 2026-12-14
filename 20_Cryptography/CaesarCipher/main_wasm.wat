;; Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024     "HI" (2 bytes)          1040   the message (45 bytes)
  ;;   2048     scratch: encrypted text 3072   scratch: decrypted text
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "HI")
  (data (i32.const 1040) "The quick brown fox jumped over the lazy dogs")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; copy len bytes from ptr to the output buffer, then a newline
  (func $put_line (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the cipher: rotate letters of src[0..len) by key into dst ----
  (func $rot (param $src i32) (param $len i32) (param $key i32) (param $dst i32)
    (local $i i32) (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
          (then
            (local.set $c
              (i32.add (i32.const 97)
                (i32.rem_u
                  (i32.add (i32.sub (local.get $c) (i32.const 97)) (local.get $key))
                  (i32.const 26)))))
          (else
            (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
              (then
                (local.set $c
                  (i32.add (i32.const 65)
                    (i32.rem_u
                      (i32.add (i32.sub (local.get $c) (i32.const 65)) (local.get $key))
                      (i32.const 26))))))))
        (i32.store8 (i32.add (local.get $dst) (local.get $i)) (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    ;; The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    (call $rot (i32.const 1024) (i32.const 2) (i32.const 2) (i32.const 2048))
    (call $put_line (i32.const 2048) (i32.const 2))
    (call $rot (i32.const 1024) (i32.const 2) (i32.const 20) (i32.const 2048))
    (call $put_line (i32.const 2048) (i32.const 2))

    (call $put_line (i32.const 1040) (i32.const 45))
    (call $rot (i32.const 1040) (i32.const 45) (i32.const 11) (i32.const 2048))
    (call $put_line (i32.const 2048) (i32.const 45))
    (call $rot (i32.const 2048) (i32.const 45) (i32.const 15) (i32.const 3072))
    (call $put_line (i32.const 3072) (i32.const 45))
    (call $flush)))
