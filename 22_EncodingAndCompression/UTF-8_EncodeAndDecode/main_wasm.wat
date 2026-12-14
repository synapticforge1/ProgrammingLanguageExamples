;; Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
;; Transliterated from main_c3.c3 (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   128..131 UTF-8 bytes of the code point    160..163  UTF-8 bytes of the decoded code point
  ;;   1024..   the five code points (i32)       1056..    the five name lengths (i32)
  ;;   2048..   the five names, 64 bytes apart   4096..    output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; U+0041 U+00F6 U+0416 U+20AC U+1D11E as little-endian i32 values
  (data (i32.const 1024)
    "\41\00\00\00" "\f6\00\00\00" "\16\04\00\00" "\ac\20\00\00" "\1e\d1\01\00")
  ;; name lengths 22 35 27 9 21
  (data (i32.const 1056)
    "\16\00\00\00" "\23\00\00\00" "\1b\00\00\00" "\09\00\00\00" "\15\00\00\00")
  ;; Wasm has no Unicode character names, so the five names are in the data segments.
  (data (i32.const 2048) "LATIN CAPITAL LETTER A")
  (data (i32.const 2112) "LATIN SMALL LETTER O WITH DIAERESIS")
  (data (i32.const 2176) "CYRILLIC CAPITAL LETTER ZHE")
  (data (i32.const 2240) "EURO SIGN")
  (data (i32.const 2304) "MUSICAL SYMBOL G CLEF")
  (data (i32.const 3072) "Char  Name                                 Unicode  UTF-8         Decoded\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  ;; copy $len bytes from $src to the output buffer
  (func $put_bytes (param $src i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; print $v in upper-case hex, left-padded with zeros to $width digits
  (func $put_hex (param $v i32) (param $width i32) (local $p i32) (local $d i32) (local $count i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (local.set $d (i32.and (local.get $v) (i32.const 15)))
      (i32.store8 (local.get $p)
        (select (i32.add (local.get $d) (i32.const 48))
                (i32.add (local.get $d) (i32.const 55))
                (i32.lt_u (local.get $d) (i32.const 10))))
      (local.set $v (i32.shr_u (local.get $v) (i32.const 4)))
      (local.set $count (i32.add (local.get $count) (i32.const 1)))
      (br_if $digits (i32.or (i32.ne (local.get $v) (i32.const 0))
                             (i32.lt_u (local.get $count) (local.get $width)))))
    (call $put_bytes (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the encoder: code point to 1-4 UTF-8 bytes at $buf; returns the byte count ----
  (func $encode (param $cp i32) (param $buf i32) (result i32)
    (if (i32.lt_u (local.get $cp) (i32.const 0x80))
      (then
        (i32.store8 (local.get $buf) (local.get $cp))
        (return (i32.const 1))))
    (if (i32.lt_u (local.get $cp) (i32.const 0x800))
      (then
        (i32.store8 (local.get $buf)
          (i32.or (i32.const 0xC0) (i32.shr_u (local.get $cp) (i32.const 6))))
        (i32.store8 offset=1 (local.get $buf)
          (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F))))
        (return (i32.const 2))))
    (if (i32.lt_u (local.get $cp) (i32.const 0x10000))
      (then
        (i32.store8 (local.get $buf)
          (i32.or (i32.const 0xE0) (i32.shr_u (local.get $cp) (i32.const 12))))
        (i32.store8 offset=1 (local.get $buf)
          (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 6)) (i32.const 0x3F))))
        (i32.store8 offset=2 (local.get $buf)
          (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F))))
        (return (i32.const 3))))
    (i32.store8 (local.get $buf)
      (i32.or (i32.const 0xF0) (i32.shr_u (local.get $cp) (i32.const 18))))
    (i32.store8 offset=1 (local.get $buf)
      (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 12)) (i32.const 0x3F))))
    (i32.store8 offset=2 (local.get $buf)
      (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $cp) (i32.const 6)) (i32.const 0x3F))))
    (i32.store8 offset=3 (local.get $buf)
      (i32.or (i32.const 0x80) (i32.and (local.get $cp) (i32.const 0x3F))))
    (i32.const 4))

  ;; ---- the decoder: the UTF-8 bytes at $buf back to a code point ----
  (func $decode (param $buf i32) (result i32) (local $b0 i32)
    (local.set $b0 (i32.load8_u (local.get $buf)))
    (if (i32.lt_u (local.get $b0) (i32.const 0x80))
      (then (return (local.get $b0))))
    (if (i32.lt_u (local.get $b0) (i32.const 0xE0))
      (then
        (return
          (i32.or
            (i32.shl (i32.and (local.get $b0) (i32.const 0x1F)) (i32.const 6))
            (i32.and (i32.load8_u offset=1 (local.get $buf)) (i32.const 0x3F))))))
    (if (i32.lt_u (local.get $b0) (i32.const 0xF0))
      (then
        (return
          (i32.or
            (i32.or
              (i32.shl (i32.and (local.get $b0) (i32.const 0x0F)) (i32.const 12))
              (i32.shl (i32.and (i32.load8_u offset=1 (local.get $buf)) (i32.const 0x3F)) (i32.const 6)))
            (i32.and (i32.load8_u offset=2 (local.get $buf)) (i32.const 0x3F))))))
    (i32.or
      (i32.or
        (i32.shl (i32.and (local.get $b0) (i32.const 0x07)) (i32.const 18))
        (i32.shl (i32.and (i32.load8_u offset=1 (local.get $buf)) (i32.const 0x3F)) (i32.const 12)))
      (i32.or
        (i32.shl (i32.and (i32.load8_u offset=2 (local.get $buf)) (i32.const 0x3F)) (i32.const 6))
        (i32.and (i32.load8_u offset=3 (local.get $buf)) (i32.const 0x3F)))))

  (func (export "_start")
    (local $i i32) (local $cp i32) (local $len i32) (local $j i32) (local $nlen i32)
    (local $decoded i32) (local $alen i32) (local $hexlen i32)
    ;; header line (73 characters and a newline)
    (call $put_bytes (i32.const 3072) (i32.const 74))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 5)))
        (local.set $cp (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $len (call $encode (local.get $cp) (i32.const 128)))
        (local.set $decoded (call $decode (i32.const 128)))
        (local.set $alen (call $encode (local.get $decoded) (i32.const 160)))

        ;; the character, padded to 4 (or 5) code points, then two spaces
        (call $put_bytes (i32.const 128) (local.get $len))
        (call $put_spaces
          (select (i32.const 3) (i32.const 4) (i32.le_u (local.get $cp) (i32.const 0xFFFF))))
        (call $put_spaces (i32.const 2))
        ;; the name, padded to 35
        (local.set $nlen (i32.load (i32.add (i32.const 1056) (i32.shl (local.get $i) (i32.const 2)))))
        (call $put_bytes
          (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 6)))
          (local.get $nlen))
        (call $put_spaces (i32.sub (i32.const 35) (local.get $nlen)))
        ;; U+XXXXX
        (call $putc (i32.const 32)) (call $putc (i32.const 32))
        (call $putc (i32.const 85)) (call $putc (i32.const 43))
        (call $put_hex (local.get $cp) (i32.const 5))
        (call $put_spaces (i32.const 2))
        ;; the UTF-8 bytes in hex, padded to 12 (or 11)
        (local.set $hexlen (i32.const 0))
        (local.set $j (i32.const 0))
        (block $hexdone
          (loop $hex
            (br_if $hexdone (i32.ge_u (local.get $j) (local.get $len)))
            (if (i32.gt_u (local.get $j) (i32.const 0))
              (then
                (call $putc (i32.const 32))
                (local.set $hexlen (i32.add (local.get $hexlen) (i32.const 1)))))
            (call $put_hex (i32.load8_u (i32.add (i32.const 128) (local.get $j))) (i32.const 2))
            (local.set $hexlen (i32.add (local.get $hexlen) (i32.const 2)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $hex)))
        (call $put_spaces
          (i32.sub
            (select (i32.const 12) (i32.const 11) (i32.le_u (local.get $decoded) (i32.const 0xFFFF)))
            (local.get $hexlen)))
        (call $put_spaces (i32.const 2))
        ;; the decoded character
        (call $put_bytes (i32.const 160) (local.get $alen))
        (call $putc (i32.const 10))

        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $flush)))
