;; Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. WebAssembly has no struct types in linear memory, so the program
;; lays the layout out itself: a 16-bit word, one bit per pin, stored little-endian at a fixed address; its size is
;; the span from that address to the end of the word.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   256.. text (NUL-terminated)   1024.. pin names, 4 bytes each
  ;;   2048..2049 the RS-232 word       4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $word_at i32 (i32.const 2048))
  (global $word_end i32 (i32.const 2050))

  (data (i32.const 256) "RS-232 9-pin plug as 2 bytes of WebAssembly linear memory, one bit per pin\0a\00")
  (data (i32.const 400) "size: \00")
  (data (i32.const 420) " bytes\0a\00")
  (data (i32.const 440) "word: 0x\00")
  (data (i32.const 1024) "CD\00\00" "RD\00\00" "TD\00\00" "DTR\00" "SG\00\00" "DSR\00" "RTS\00" "CTS\00" "RI\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32) (local $c i32)
    (block $done
      (loop $next
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $done (i32.eqz (local.get $c)))
        (call $putc (local.get $c))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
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

  ;; four lowercase hex digits of the low 16 bits
  (func $put_hex4 (param $v i32) (local $shift i32) (local $n i32)
    (local.set $shift (i32.const 12))
    (loop $digit
      (local.set $n (i32.and (i32.shr_u (local.get $v) (local.get $shift)) (i32.const 15)))
      (call $putc (select
        (i32.add (i32.const 48) (local.get $n))
        (i32.add (i32.const 87) (local.get $n))
        (i32.lt_u (local.get $n) (i32.const 10))))
      (local.set $shift (i32.sub (local.get $shift) (i32.const 4)))
      (br_if $digit (i32.ge_s (local.get $shift) (i32.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start") (local $i i32) (local $word i32)
    ;; RI (bit 8), TD (bit 2) and CD (bit 0) set, stored as one 16-bit little-endian word
    (i32.store16 (global.get $word_at)
      (i32.or (i32.or (i32.shl (i32.const 1) (i32.const 8)) (i32.shl (i32.const 1) (i32.const 2)))
              (i32.shl (i32.const 1) (i32.const 0))))
    (local.set $word (i32.load16_u (global.get $word_at)))
    (call $put_cstr (i32.const 256))
    (call $put_cstr (i32.const 400))
    (call $put_int (i32.sub (global.get $word_end) (global.get $word_at)))
    (call $put_cstr (i32.const 420))
    (call $put_cstr (i32.const 440))
    (call $put_hex4 (local.get $word))
    (call $putc (i32.const 10))
    (loop $pin
      (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $putc (i32.const 32))))
      (call $put_cstr (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))))
      (call $putc (i32.const 61)) ;; '='
      (call $put_int (i32.and (i32.shr_u (local.get $word) (local.get $i)) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pin (i32.lt_u (local.get $i) (i32.const 9))))
    (call $putc (i32.const 10))
    (call $flush)))
