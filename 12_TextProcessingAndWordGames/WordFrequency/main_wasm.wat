;; Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/les_mis_135-0.txt through path_open on the preopened
;; directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
;; Words are runs of letters, digits and '_' (UTF-8 decoded by hand: Latin-1, Latin Extended-A, vulgar fractions),
;; lowercased; ties keep first-seen order. The top 10 are picked by repeated scans (largest count, lowest index).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 110)
  ;; Memory layout:
  ;;   0..7      iovec                  8..11  byte count result    12..15  opened fd
  ;;   128..     the path "rsc/les_mis_135-0.txt" (21 bytes)       192..  the header line (18 bytes)
  ;;   256..320  digits scratch
  ;;   4096..    output buffer (flushed once at the end)
  ;;   0x10000   the file text (up to 4 MB)
  ;;   0x410000  the current word (lowercased UTF-8)
  ;;   0x411000  pool of the distinct words (1 MB)
  ;;   0x520000  word offsets   0x560000  word lengths   0x5A0000  counts   0x660000  picked flags
  ;;   0x5E0000  hash table, 131072 slots of (word index + 1), 0 = empty
  (global $out (mut i32) (i32.const 4096))
  (global $pos (mut i32) (i32.const 0))
  (global $wlen (mut i32) (i32.const 0))
  (global $pool_end (mut i32) (i32.const 0x411000))
  (global $nent (mut i32) (i32.const 0))
  (global $file i32 (i32.const 0x10000))
  (global $word i32 (i32.const 0x410000))
  (global $offs i32 (i32.const 0x520000))
  (global $lens i32 (i32.const 0x560000))
  (global $counts i32 (i32.const 0x5A0000))
  (global $table i32 (i32.const 0x5E0000))
  (global $picked i32 (i32.const 0x660000))

  (data (i32.const 128) "rsc/les_mis_135-0.txt")
  (data (i32.const 192) "      WORD  COUNT\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  ;; the number $n, right-aligned in $width columns
  (func $put_int_pad (param $n i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 320))
    (loop $digit
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
      (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
      (br_if $digit (local.get $n)))
    (call $spaces (i32.sub (local.get $width) (i32.sub (i32.const 320) (local.get $p))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (i32.const 320)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; word $w, right-aligned in 10 columns
  (func $put_word (param $w i32) (local $p i32) (local $e i32) (local $len i32)
    (local.set $len (i32.load (i32.add (global.get $lens) (i32.shl (local.get $w) (i32.const 2)))))
    (local.set $p (i32.load (i32.add (global.get $offs) (i32.shl (local.get $w) (i32.const 2)))))
    (local.set $e (i32.add (local.get $p) (local.get $len)))
    (call $spaces (i32.sub (i32.const 10) (local.get $len)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; ---- reading the file: returns its length ----
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 128) (i32.const 21) (i32.const 0)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $more
        (i32.store (i32.const 0) (i32.add (global.get $file) (local.get $total)))
        (i32.store (i32.const 4) (i32.sub (i32.const 0x400000) (local.get $total)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $total (i32.add (local.get $total) (local.get $n)))
        (br $more)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  ;; ---- characters ----
  (func $between (param $c i32) (param $lo i32) (param $hi i32) (result i32)
    (i32.le_u (i32.sub (local.get $c) (local.get $lo)) (i32.sub (local.get $hi) (local.get $lo))))

  ;; like Python's \w for this text: letters, digits and '_'
  (func $is_word (param $c i32) (result i32)
    (if (i32.lt_u (local.get $c) (i32.const 0x80))
      (then
        (return (i32.or
          (i32.or (call $between (local.get $c) (i32.const 48) (i32.const 57))
                  (call $between (local.get $c) (i32.const 97) (i32.const 122)))
          (i32.or (call $between (local.get $c) (i32.const 65) (i32.const 90))
                  (i32.eq (local.get $c) (i32.const 95)))))))
    (i32.or
      (i32.or
        (i32.or (i32.eq (local.get $c) (i32.const 0xAA)) (i32.eq (local.get $c) (i32.const 0xB5)))
        (i32.or (i32.eq (local.get $c) (i32.const 0xBA)) (i32.eq (local.get $c) (i32.const 0xB2))))
      (i32.or
        (i32.or (i32.eq (local.get $c) (i32.const 0xB3)) (i32.eq (local.get $c) (i32.const 0xB9)))
        (i32.or
          (i32.or (call $between (local.get $c) (i32.const 0xBC) (i32.const 0xBE))
                  (call $between (local.get $c) (i32.const 0x100) (i32.const 0x17F)))
          (i32.and
            (call $between (local.get $c) (i32.const 0xC0) (i32.const 0xFF))
            (i32.and (i32.ne (local.get $c) (i32.const 0xD7)) (i32.ne (local.get $c) (i32.const 0xF7))))))))

  (func $lower (param $c i32) (result i32)
    (if (call $between (local.get $c) (i32.const 65) (i32.const 90))
      (then (return (i32.add (local.get $c) (i32.const 32)))))
    (if (i32.eq (local.get $c) (i32.const 0x152))
      (then (return (i32.const 0x153))))
    (if (i32.and (call $between (local.get $c) (i32.const 0xC0) (i32.const 0xDE))
                 (i32.ne (local.get $c) (i32.const 0xD7)))
      (then (return (i32.add (local.get $c) (i32.const 32)))))
    (local.get $c))

  ;; decode the UTF-8 code point at $pos and advance
  (func $next_cp (param $total i32) (result i32) (local $c i32) (local $extra i32)
    (local.set $c (i32.load8_u (i32.add (global.get $file) (global.get $pos))))
    (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
    (local.set $extra (i32.add
      (i32.add (i32.ge_u (local.get $c) (i32.const 0xC0)) (i32.ge_u (local.get $c) (i32.const 0xE0)))
      (i32.ge_u (local.get $c) (i32.const 0xF0))))
    (if (local.get $extra)
      (then
        (local.set $c (i32.and (local.get $c) (i32.shr_u (i32.const 0x3F) (local.get $extra))))
        (block $done
          (loop $more
            (br_if $done (i32.eqz (local.get $extra)))
            (br_if $done (i32.ge_u (global.get $pos) (local.get $total)))
            (local.set $c (i32.or (i32.shl (local.get $c) (i32.const 6))
              (i32.and (i32.load8_u (i32.add (global.get $file) (global.get $pos))) (i32.const 0x3F))))
            (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
            (local.set $extra (i32.sub (local.get $extra) (i32.const 1)))
            (br $more)))))
    (local.get $c))

  ;; append the code point to the current word as UTF-8
  (func $append (param $c i32) (local $p i32)
    (local.set $p (i32.add (global.get $word) (global.get $wlen)))
    (if (i32.lt_u (local.get $c) (i32.const 0x80))
      (then
        (i32.store8 (local.get $p) (local.get $c))
        (global.set $wlen (i32.add (global.get $wlen) (i32.const 1))))
      (else
        (if (i32.lt_u (local.get $c) (i32.const 0x800))
          (then
            (i32.store8 (local.get $p) (i32.or (i32.const 0xC0) (i32.shr_u (local.get $c) (i32.const 6))))
            (i32.store8 (i32.add (local.get $p) (i32.const 1))
              (i32.or (i32.const 0x80) (i32.and (local.get $c) (i32.const 0x3F))))
            (global.set $wlen (i32.add (global.get $wlen) (i32.const 2))))
          (else
            (i32.store8 (local.get $p) (i32.or (i32.const 0xE0) (i32.shr_u (local.get $c) (i32.const 12))))
            (i32.store8 (i32.add (local.get $p) (i32.const 1))
              (i32.or (i32.const 0x80) (i32.and (i32.shr_u (local.get $c) (i32.const 6)) (i32.const 0x3F))))
            (i32.store8 (i32.add (local.get $p) (i32.const 2))
              (i32.or (i32.const 0x80) (i32.and (local.get $c) (i32.const 0x3F))))
            (global.set $wlen (i32.add (global.get $wlen) (i32.const 3))))))))

  ;; are the current word and word $idx the same?
  (func $same (param $idx i32) (result i32) (local $p i32) (local $i i32)
    (if (i32.ne (i32.load (i32.add (global.get $lens) (i32.shl (local.get $idx) (i32.const 2))))
                (global.get $wlen))
      (then (return (i32.const 0))))
    (local.set $p (i32.load (i32.add (global.get $offs) (i32.shl (local.get $idx) (i32.const 2)))))
    (block $differ
      (loop $next
        (br_if $differ (i32.ge_u (local.get $i) (global.get $wlen)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $p) (local.get $i)))
                    (i32.load8_u (i32.add (global.get $word) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; count the current word (FNV-1a hash, linear probing), then clear it
  (func $add_word
    (local $h i32) (local $i i32) (local $slot i32) (local $e i32) (local $idx i32)
    (local.set $h (i32.const 0x811c9dc5))
    (block $hashed
      (loop $hash
        (br_if $hashed (i32.ge_u (local.get $i) (global.get $wlen)))
        (local.set $h (i32.mul
          (i32.xor (local.get $h) (i32.load8_u (i32.add (global.get $word) (local.get $i))))
          (i32.const 0x01000193)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $hash)))
    (local.set $slot (i32.and (local.get $h) (i32.const 0x1FFFF)))
    (block $placed
      (loop $probe
        (local.set $e (i32.load (i32.add (global.get $table) (i32.shl (local.get $slot) (i32.const 2)))))
        (if (i32.eqz (local.get $e))
          (then
            (local.set $idx (global.get $nent))
            (i32.store (i32.add (global.get $offs) (i32.shl (local.get $idx) (i32.const 2))) (global.get $pool_end))
            (i32.store (i32.add (global.get $lens) (i32.shl (local.get $idx) (i32.const 2))) (global.get $wlen))
            (i32.store (i32.add (global.get $counts) (i32.shl (local.get $idx) (i32.const 2))) (i32.const 1))
            (memory.copy (global.get $pool_end) (global.get $word) (global.get $wlen))
            (global.set $pool_end (i32.add (global.get $pool_end) (global.get $wlen)))
            (i32.store (i32.add (global.get $table) (i32.shl (local.get $slot) (i32.const 2)))
              (i32.add (local.get $idx) (i32.const 1)))
            (global.set $nent (i32.add (global.get $nent) (i32.const 1)))
            (br $placed)))
        (local.set $idx (i32.sub (local.get $e) (i32.const 1)))
        (if (call $same (local.get $idx))
          (then
            (i32.store (i32.add (global.get $counts) (i32.shl (local.get $idx) (i32.const 2)))
              (i32.add (i32.load (i32.add (global.get $counts) (i32.shl (local.get $idx) (i32.const 2))))
                       (i32.const 1)))
            (br $placed)))
        (local.set $slot (i32.and (i32.add (local.get $slot) (i32.const 1)) (i32.const 0x1FFFF)))
        (br $probe)))
    (global.set $wlen (i32.const 0)))

  (func (export "_start")
    (local $total i32) (local $cp i32) (local $r i32) (local $i i32) (local $best i32) (local $bestc i32)
    (local $c i32)
    (local.set $total (call $read_file))
    (block $all
      (loop $next
        (br_if $all (i32.ge_u (global.get $pos) (local.get $total)))
        (local.set $cp (call $next_cp (local.get $total)))
        (if (call $is_word (local.get $cp))
          (then (call $append (call $lower (local.get $cp))))
          (else (if (global.get $wlen) (then (call $add_word)))))
        (br $next)))
    (if (global.get $wlen) (then (call $add_word)))
    ;; header
    (local.set $i (i32.const 0))
    (loop $hdr
      (call $putc (i32.load8_u (i32.add (i32.const 192) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $hdr (i32.lt_u (local.get $i) (i32.const 18))))
    ;; the 10 most common: largest count, lowest index on ties
    (block $rows
      (loop $row
        (br_if $rows (i32.ge_u (local.get $r) (i32.const 10)))
        (local.set $best (i32.const -1))
        (local.set $bestc (i32.const 0))
        (local.set $i (i32.const 0))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $i) (global.get $nent)))
            (local.set $c (i32.load (i32.add (global.get $counts) (i32.shl (local.get $i) (i32.const 2)))))
            (if (i32.and
                  (i32.eqz (i32.load (i32.add (global.get $picked) (i32.shl (local.get $i) (i32.const 2)))))
                  (i32.gt_u (local.get $c) (local.get $bestc)))
              (then (local.set $best (local.get $i)) (local.set $bestc (local.get $c))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $scan)))
        (br_if $rows (i32.lt_s (local.get $best) (i32.const 0)))
        (i32.store (i32.add (global.get $picked) (i32.shl (local.get $best) (i32.const 2))) (i32.const 1))
        (call $put_word (local.get $best))
        (call $putc (i32.const 32))
        (call $put_int_pad (local.get $bestc) (i32.const 6))
        (call $putc (i32.const 10))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $row)))
    (call $flush)))
