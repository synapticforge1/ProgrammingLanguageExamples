;; Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Builds the Morse codes and 16-bit PCM samples (a triangle wave, integer
;; arithmetic only) in memory and writes morse.wav through path_open on the preopened directory (fd 3), so run it with
;; the folder preopened: wasmtime run --dir . main_wasm.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 24)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result   12..15  opened fd
  ;;   64..80   scratch for int->text
  ;;   128..    NUL-terminated text pieces
  ;;   512..    the 55 characters of the Morse table      1024..  their codes, 8 bytes each (NUL padded)
  ;;   2048..   text output buffer       8192..  the WAV file (44-byte header, then the samples)

  (data (i32.const 128) "The red fox chased the black sheep.\00")
  (data (i32.const 192) "Message: \00")
  (data (i32.const 224) "   \00")
  (data (i32.const 256) "?\00")
  (data (i32.const 288) "RIFF")
  (data (i32.const 296) "WAVEfmt ")
  (data (i32.const 312) "data")
  (data (i32.const 320) "morse.wav")
  (data (i32.const 352) "Wrote morse.wav: \00")
  (data (i32.const 384) " bytes, checksum \00")
  (data (i32.const 512) "!\22$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_")
  (data (i32.const 1024)
    "---.\00\00\00\00" ".-..-.\00\00" "...-..-\00" ".----.\00\00" "-.--.\00\00\00"
    "-.--.-\00\00" ".-.-.\00\00\00" "--..--\00\00" "-....-\00\00" ".-.-.-\00\00"
    "-..-.\00\00\00" "-----\00\00\00" ".----\00\00\00" "..---\00\00\00" "...--\00\00\00"
    "....-\00\00\00" ".....\00\00\00" "-....\00\00\00" "--...\00\00\00" "---..\00\00\00"
    "----.\00\00\00" "---...\00\00" "-.-.-.\00\00" "-...-\00\00\00" "..--..\00\00"
    ".--.-.\00\00" ".-\00\00\00\00\00\00" "-...\00\00\00\00" "-.-.\00\00\00\00" "-..\00\00\00\00\00"
    ".\00\00\00\00\00\00\00" "..-.\00\00\00\00" "--.\00\00\00\00\00" "....\00\00\00\00" "..\00\00\00\00\00\00"
    ".---\00\00\00\00" "-.-\00\00\00\00\00" ".-..\00\00\00\00" "--\00\00\00\00\00\00" "-.\00\00\00\00\00\00"
    "---\00\00\00\00\00" ".--.\00\00\00\00" "--.-\00\00\00\00" ".-.\00\00\00\00\00" "...\00\00\00\00\00"
    "-\00\00\00\00\00\00\00" "..-\00\00\00\00\00" "...-\00\00\00\00" ".--\00\00\00\00\00" "-..-\00\00\00\00"
    "-.--\00\00\00\00" "--..\00\00\00\00" "-.--.\00\00\00" "-.--.-\00\00" "..--.-\00\00"
  )

  (global $out (mut i32) (i32.const 2048))
  (global $wpos (mut i32) (i32.const 8192))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (block $done
      (loop $l
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $l))))

  ;; unsigned decimal
  (func $put_int (param $n i32)
    (local $p i32)
    (local.set $p (i32.const 80))
    (if (i32.eqz (local.get $n))
      (then (call $putc (i32.const 48)) (return)))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (local.get $n)))
        (local.set $p (i32.sub (local.get $p) (i32.const 1)))
        (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
        (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
        (br $l)))
    (loop $w
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $w (i32.lt_u (local.get $p) (i32.const 80)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 2048))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 2048)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 2048)))

  ;; ---- WAV helpers ----
  ;; Append duration_ms of tone (freq <> 0) or silence: integer-only triangle wave, 16-bit samples.
  (func $seg (param $freq i32) (param $ms i32)
    (local $count i32) (local $i i32) (local $p i32) (local $q i32)
    (local.set $count (i32.div_u (i32.mul (i32.const 44100) (local.get $ms)) (i32.const 1000)))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $count)))
        (local.set $q (i32.const 0))
        (if (i32.ne (local.get $freq) (i32.const 0))
          (then
            (local.set $p (i32.rem_u (i32.mul (local.get $i) (local.get $freq)) (i32.const 44100)))
            (if (i32.lt_u (local.get $p) (i32.const 11025))
              (then (local.set $q (local.get $p)))
              (else
                (if (i32.lt_u (local.get $p) (i32.const 33075))
                  (then (local.set $q (i32.sub (i32.const 22050) (local.get $p))))
                  (else (local.set $q (i32.sub (local.get $p) (i32.const 44100)))))))
            (local.set $q (i32.mul (i32.const 2) (local.get $q)))))
        (i32.store16 (global.get $wpos) (local.get $q))
        (global.set $wpos (i32.add (global.get $wpos) (i32.const 2)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; little-endian integer of n bytes at $wpos
  (func $put (param $v i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (global.get $wpos)
          (i32.and (i32.shr_u (local.get $v) (i32.mul (i32.const 8) (local.get $i))) (i32.const 255)))
        (global.set $wpos (i32.add (global.get $wpos) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  ;; copy n bytes from p to $wpos
  (func $put_bytes (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (global.get $wpos) (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (global.set $wpos (i32.add (global.get $wpos) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  (func (export "_start")
    (local $i i32) (local $c i32) (local $x i32) (local $k i32) (local $code i32) (local $m i32)
    (local $data i32) (local $total i32) (local $sum i32)
    (call $put_cstr (i32.const 192))
    (call $put_cstr (i32.const 128))
    (call $putc (i32.const 10))
    ;; samples start after the 44-byte header
    (global.set $wpos (i32.const 8236))
    ;; message has 35 characters; i = 35 is the end of the last word
    (loop $chars
      (local.set $c (i32.const 32))
      (if (i32.lt_u (local.get $i) (i32.const 35))
        (then (local.set $c (i32.load8_u (i32.add (i32.const 128) (local.get $i))))))
      (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
        (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
      (if (i32.eq (local.get $c) (i32.const 32))
        (then
          (call $seg (i32.const 0) (i32.const 200))     ;; gap between words (7E in all)
          (call $put_cstr (i32.const 224)))
        (else
          ;; look the character up in the table; unknown characters use "?"
          (local.set $code (i32.const 256))
          (local.set $k (i32.const 0))
          (block $found
            (loop $find
              (br_if $found (i32.ge_u (local.get $k) (i32.const 55)))
              (if (i32.eq (i32.load8_u (i32.add (i32.const 512) (local.get $k))) (local.get $c))
                (then
                  (local.set $code (i32.add (i32.const 1024) (i32.mul (local.get $k) (i32.const 8))))
                  (br $found)))
              (local.set $k (i32.add (local.get $k) (i32.const 1)))
              (br $find)))
          (call $put_cstr (local.get $code))
          (call $putc (i32.const 32))
          (local.set $m (local.get $code))
          (block $elements
            (loop $el
              (br_if $elements (i32.eqz (i32.load8_u (local.get $m))))
              (if (i32.eq (i32.load8_u (local.get $m)) (i32.const 45))
                (then (call $seg (i32.const 1280) (i32.const 150)))
                (else (call $seg (i32.const 1280) (i32.const 50))))
              (call $seg (i32.const 0) (i32.const 50))   ;; gap inside a letter (1E)
              (local.set $m (i32.add (local.get $m) (i32.const 1)))
              (br $el)))
          (call $seg (i32.const 0) (i32.const 100))      ;; gap between letters (3E in all)
          ))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $chars (i32.le_u (local.get $i) (i32.const 35))))
    (call $putc (i32.const 10))

    ;; RIFF/WAVE, PCM, 16-bit mono: fill in the header
    (local.set $total (i32.sub (global.get $wpos) (i32.const 8192)))
    (local.set $data (i32.sub (local.get $total) (i32.const 44)))
    (global.set $wpos (i32.const 8192))
    (call $put_bytes (i32.const 288) (i32.const 4))
    (call $put (i32.add (i32.const 36) (local.get $data)) (i32.const 4))
    (call $put_bytes (i32.const 296) (i32.const 8))
    (call $put (i32.const 16) (i32.const 4))
    (call $put (i32.const 1) (i32.const 2))
    (call $put (i32.const 1) (i32.const 2))
    (call $put (i32.const 44100) (i32.const 4))
    (call $put (i32.const 88200) (i32.const 4))
    (call $put (i32.const 2) (i32.const 2))
    (call $put (i32.const 16) (i32.const 2))
    (call $put_bytes (i32.const 312) (i32.const 4))
    (call $put (local.get $data) (i32.const 4))

    ;; checksum: sum of all bytes
    (local.set $i (i32.const 0))
    (block $sd
      (loop $sl
        (br_if $sd (i32.ge_u (local.get $i) (local.get $total)))
        (local.set $sum (i32.add (local.get $sum) (i32.load8_u (i32.add (i32.const 8192) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $sl)))

    ;; write morse.wav (fd 3 is the preopened directory); O_CREAT|O_TRUNC = 9
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 320) (i32.const 9) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (call $putc (i32.const 33)) (call $flush) (return)))
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (local.get $total))
    (drop (call $fd_write (i32.load (i32.const 12)) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (i32.load (i32.const 12))))

    (call $put_cstr (i32.const 352))
    (call $put_int (local.get $total))
    (call $put_cstr (i32.const 384))
    (call $put_int (local.get $sum))
    (call $putc (i32.const 10))
    (call $flush)))
