;; Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: reads rsc/favicon.ico from the preopened directory (fd 3).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 bytes read / written   12..15 opened fd
  ;;   256 "rsc/favicon.ico" (15)   512 base64 alphabet (64)
  ;;   8192..16383 file bytes (3638 are used)   16384..32767 output buffer
  (global $out (mut i32) (i32.const 16384))
  (global $in i32 (i32.const 8192))

  (data (i32.const 256) "rsc/favicon.ico")
  (data (i32.const 512) "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_alpha (param $i i32)
    (call $putc (i32.load8_u (i32.add (i32.const 512) (local.get $i)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  (func $main (export "_start")
    (local $fd i32) (local $len i32) (local $n i32) (local $i i32) (local $rest i32) (local $u i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 15) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $in) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 8192) (local.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    (block $done
      (loop $enc
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $rest (i32.sub (local.get $len) (local.get $i)))
        ;; u = b0 << 16 | b1 << 8 | b2, missing bytes count as 0
        (local.set $u (i32.shl (i32.load8_u (i32.add (global.get $in) (local.get $i))) (i32.const 16)))
        (if (i32.gt_u (local.get $rest) (i32.const 1))
          (then (local.set $u (i32.or (local.get $u)
            (i32.shl (i32.load8_u (i32.add (global.get $in) (i32.add (local.get $i) (i32.const 1)))) (i32.const 8))))))
        (if (i32.gt_u (local.get $rest) (i32.const 2))
          (then (local.set $u (i32.or (local.get $u)
            (i32.load8_u (i32.add (global.get $in) (i32.add (local.get $i) (i32.const 2))))))))
        (call $put_alpha (i32.shr_u (local.get $u) (i32.const 18)))
        (call $put_alpha (i32.and (i32.shr_u (local.get $u) (i32.const 12)) (i32.const 63)))
        (if (i32.lt_u (local.get $rest) (i32.const 2))
          (then (call $putc (i32.const 61)))
          (else (call $put_alpha (i32.and (i32.shr_u (local.get $u) (i32.const 6)) (i32.const 63)))))
        (if (i32.lt_u (local.get $rest) (i32.const 3))
          (then (call $putc (i32.const 61)))
          (else (call $put_alpha (i32.and (local.get $u) (i32.const 63)))))
        (local.set $i (i32.add (local.get $i) (i32.const 3)))
        (br $enc)))
    (call $putc (i32.const 10))
    (call $flush)))
