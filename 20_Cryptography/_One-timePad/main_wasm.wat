;; Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/pad.1tp, writes and deletes the temporary copy through path_open /
;; path_unlink_file on the preopened directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read" (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close" (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file" (func $path_unlink (param i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 byte count   12..15 fd
  ;;   256.. text pieces (NUL-terminated); 512 the message
  ;;   4096..8191 file buffer          12288 plaintext, 12544 key, 12800 ciphertext, 13056 decrypted
  ;;   16384.. output buffer
  (data (i32.const 256) "rsc/pad.1tp\00")                          ;; PAD, 11 bytes
  (data (i32.const 272) "otp_demo.1tp\00")                     ;; COPY, 12 bytes
  (data (i32.const 288) "Pad copy \00")
  (data (i32.const 304) ": \00")
  (data (i32.const 320) " lines, \00")
  (data (i32.const 336) " used\0a\00")
  (data (i32.const 352) "Message    : \00")
  (data (i32.const 368) "Plaintext  : \00")
  (data (i32.const 384) "Pad line   : \00")
  (data (i32.const 400) "Key letters: \00")
  (data (i32.const 416) "Ciphertext : \00")
  (data (i32.const 432) "Pad copy after encryption:\0a\00")
  (data (i32.const 464) "Decrypted  : \00")
  (data (i32.const 480) "Pad copy deleted.\0a\00")
  (data (i32.const 512) "SEND MORE MONEY TO THE OLD MILL AT NOON\00")

  (global $out (mut i32) (i32.const 16384))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32)
    (local $i i32)
    (loop $l
      (if (i32.lt_u (local.get $i) (local.get $n))
        (then
          (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $l)))))

  (func $put_cstr (param $p i32)
    (loop $l
      (if (i32.load8_u (local.get $p))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $l)))))

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; Read a whole file (name, length) into dest; returns the byte count.
  (func $read_file (param $name i32) (param $nlen i32) (param $dest i32) (result i32)
    (local $fd i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (local.get $nlen) (i32.const 0)
            (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $dest))
    (i32.store (i32.const 4) (i32.const 4096))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $n))

  ;; Write n bytes from src to a file, creating or truncating it (O_CREAT|O_TRUNC = 9).
  (func $write_file (param $name i32) (param $nlen i32) (param $src i32) (param $n i32)
    (local $fd i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (local.get $nlen) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return)))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (local.get $src))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; Copy the letters A-Z of the text at p (to NUL or newline, lowercase folded) into dest; at most max. Returns the count.
  (func $letters (param $p i32) (param $dest i32) (param $max i32) (result i32)
    (local $c i32) (local $n i32)
    (block $done
      (loop $l
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $done (i32.eqz (local.get $c)))
        (br_if $done (i32.eq (local.get $c) (i32.const 10)))
        (br_if $done (i32.ge_u (local.get $n) (local.get $max)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
          (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then
            (i32.store8 (i32.add (local.get $dest) (local.get $n)) (local.get $c))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $l)))
    (local.get $n))

  ;; Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
  (func $shift (param $src i32) (param $key i32) (param $n i32) (param $sign i32) (param $dest i32)
    (local $i i32)
    (loop $l
      (if (i32.lt_u (local.get $i) (local.get $n))
        (then
          (i32.store8 (i32.add (local.get $dest) (local.get $i))
            (i32.add (i32.const 65)
              (i32.rem_u
                (i32.add
                  (i32.add
                    (i32.sub (i32.load8_u (i32.add (local.get $src) (local.get $i))) (i32.const 65))
                    (i32.mul (local.get $sign)
                      (i32.sub (i32.load8_u (i32.add (local.get $key) (local.get $i))) (i32.const 65))))
                  (i32.const 26))
                (i32.const 26))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $l)))))

  ;; Print the file buffer line by line, trailing spaces removed.
  (func $print_lines (param $n i32)
    (local $p i32) (local $e i32) (local $t i32)
    (loop $l
      (if (i32.lt_u (local.get $p) (local.get $n))
        (then
          (local.set $e (local.get $p))
          (block $found
            (loop $scan
              (br_if $found (i32.eq (i32.load8_u (i32.add (i32.const 4096) (local.get $e))) (i32.const 10)))
              (local.set $e (i32.add (local.get $e) (i32.const 1)))
              (br $scan)))
          (local.set $t (local.get $e))
          (block $trimmed
            (loop $trim
              (br_if $trimmed (i32.le_u (local.get $t) (local.get $p)))
              (br_if $trimmed
                (i32.ne (i32.load8_u (i32.add (i32.const 4096) (i32.sub (local.get $t) (i32.const 1)))) (i32.const 32)))
              (local.set $t (i32.sub (local.get $t) (i32.const 1)))
              (br $trim)))
          (call $put_mem (i32.add (i32.const 4096) (local.get $p)) (i32.sub (local.get $t) (local.get $p)))
          (call $putc (i32.const 10))
          (local.set $p (i32.add (local.get $e) (i32.const 1)))
          (br $l)))))

  (func (export "_start")
    (local $n i32) (local $p i32) (local $lines i32) (local $used i32)
    (local $start i32) (local $idx i32) (local $found i32) (local $plen i32) (local $c i32)

    ;; copy the pad to the temporary file
    (local.set $n (call $read_file (i32.const 256) (i32.const 11) (i32.const 4096)))
    (call $write_file (i32.const 272) (i32.const 12) (i32.const 4096) (local.get $n))
    (local.set $n (call $read_file (i32.const 272) (i32.const 12) (i32.const 4096)))

    ;; count the lines and the used ones; remember the first unused line
    (loop $l
      (if (i32.lt_u (local.get $p) (local.get $n))
        (then
          (if (i32.or (i32.eqz (local.get $p))
                      (i32.eq (i32.load8_u (i32.add (i32.const 4095) (local.get $p))) (i32.const 10)))
            (then
              (local.set $c (i32.load8_u (i32.add (i32.const 4096) (local.get $p))))
              (local.set $lines (i32.add (local.get $lines) (i32.const 1)))
              (if (i32.eq (local.get $c) (i32.const 45))
                (then (local.set $used (i32.add (local.get $used) (i32.const 1)))))
              (if (i32.and (i32.eqz (local.get $found)) (i32.eq (local.get $c) (i32.const 32)))
                (then
                  (local.set $found (i32.const 1))
                  (local.set $start (local.get $p))
                  (local.set $idx (i32.sub (local.get $lines) (i32.const 1)))))))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $l))))

    (call $put_cstr (i32.const 288)) (call $put_cstr (i32.const 272)) (call $put_cstr (i32.const 304))
    (call $put_int (local.get $lines)) (call $put_cstr (i32.const 320))
    (call $put_int (local.get $used)) (call $put_cstr (i32.const 336))

    (local.set $plen (call $letters (i32.const 512) (i32.const 12288) (i32.const 255)))
    (call $put_cstr (i32.const 352)) (call $put_cstr (i32.const 512)) (call $putc (i32.const 10))
    (call $put_cstr (i32.const 368)) (call $put_mem (i32.const 12288) (local.get $plen)) (call $putc (i32.const 10))

    ;; key = the first plen letters of the unused line, which is then marked used with '-'
    (drop (call $letters (i32.add (i32.const 4096) (local.get $start)) (i32.const 12544) (local.get $plen)))
    (i32.store8 (i32.add (i32.const 4096) (local.get $start)) (i32.const 45))
    (call $put_cstr (i32.const 384)) (call $put_int (i32.add (local.get $idx) (i32.const 1))) (call $putc (i32.const 10))
    (call $put_cstr (i32.const 400)) (call $put_mem (i32.const 12544) (local.get $plen)) (call $putc (i32.const 10))
    (call $shift (i32.const 12288) (i32.const 12544) (local.get $plen) (i32.const 1) (i32.const 12800))
    (call $put_cstr (i32.const 416)) (call $put_mem (i32.const 12800) (local.get $plen)) (call $putc (i32.const 10))
    (call $write_file (i32.const 272) (i32.const 12) (i32.const 4096) (local.get $n))

    (call $put_cstr (i32.const 432))
    (local.set $n (call $read_file (i32.const 272) (i32.const 12) (i32.const 4096)))
    (call $print_lines (local.get $n))

    ;; the receiver's side: the same line, now marked used, decrypts the message
    (drop (call $letters (i32.add (i32.const 4096) (local.get $start)) (i32.const 12544) (local.get $plen)))
    (call $shift (i32.const 12800) (i32.const 12544) (local.get $plen) (i32.const -1) (i32.const 13056))
    (call $put_cstr (i32.const 464)) (call $put_mem (i32.const 13056) (local.get $plen)) (call $putc (i32.const 10))

    (drop (call $path_unlink (i32.const 3) (i32.const 272) (i32.const 12)))
    (call $put_cstr (i32.const 480))
    (call $flush)))
