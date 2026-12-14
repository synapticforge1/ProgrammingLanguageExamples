;; Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024     PRINTABLE (100 bytes)   1200  the shuffled key (100 bytes)
  ;;   1400     "A simple example." (17) 1500  encoded (17)   1600  decoded (17)
  ;;   2000..   output labels           4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $printable i32 (i32.const 1024))
  (global $key i32 (i32.const 1200))
  (global $orig i32 (i32.const 1400))
  (global $enc i32 (i32.const 1500))
  (global $dec i32 (i32.const 1600))

  ;; 0-9a-zA-Z, then punctuation (\22 = ", \27 = ', \5c = \), then space, tab, LF, CR, VT, FF
  (data (i32.const 1024)
    "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\22#$%&\27()*+,-./:;<=>?@[\5c]^_`{|}~ \09\0a\0d\0b\0c")
  (data (i32.const 1400) "A simple example.")
  (data (i32.const 2000) "The original is: ")                     ;; 17
  (data (i32.const 2032) "Encoding it with the key: ")            ;; 26
  (data (i32.const 2064) "Gives: ")                               ;; 7
  (data (i32.const 2096) "Decoding it by the same key gives: ")   ;; 35

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_bytes (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the cipher ----
  ;; index of byte $c among the 100 bytes at $base
  (func $index_of (param $base i32) (param $c i32) (result i32) (local $i i32)
    (loop $next
      (if (i32.eq (i32.load8_u (i32.add (local.get $base) (local.get $i))) (local.get $c))
        (then (return (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 100))))
    (i32.const -1))

  ;; key = PRINTABLE shuffled with the minstd generator (start 1, state = state * 48271 mod 2147483647)
  (func $shuffle (local $i i32) (local $j i32) (local $t i32) (local $state i64)
    (memory.copy (global.get $key) (global.get $printable) (i32.const 100))
    (local.set $state (i64.const 1))
    (local.set $i (i32.const 99))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $i) (i32.const 0)))
        (local.set $state
          (i64.rem_u (i64.mul (local.get $state) (i64.const 48271)) (i64.const 2147483647)))
        (local.set $j
          (i32.wrap_i64 (i64.rem_u (local.get $state) (i64.extend_i32_u (i32.add (local.get $i) (i32.const 1))))))
        (local.set $t (i32.load8_u (i32.add (global.get $key) (local.get $i))))
        (i32.store8 (i32.add (global.get $key) (local.get $i))
          (i32.load8_u (i32.add (global.get $key) (local.get $j))))
        (i32.store8 (i32.add (global.get $key) (local.get $j)) (local.get $t))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $next))))

  ;; dst[i] = to[index_of(from, src[i])] for the 17 bytes of the text
  (func $map (param $src i32) (param $dst i32) (param $from i32) (param $to i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 17)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
          (i32.load8_u (i32.add (local.get $to)
            (call $index_of (local.get $from)
              (i32.load8_u (i32.add (local.get $src) (local.get $i)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    (call $shuffle)
    (call $map (global.get $orig) (global.get $enc) (global.get $printable) (global.get $key))
    (call $map (global.get $enc) (global.get $dec) (global.get $key) (global.get $printable))
    (call $put_bytes (i32.const 2000) (i32.const 17))
    (call $put_bytes (global.get $orig) (i32.const 17))
    (call $putc (i32.const 10))
    (call $put_bytes (i32.const 2032) (i32.const 26))
    (call $put_bytes (global.get $key) (i32.const 100))
    (call $putc (i32.const 10))
    (call $put_bytes (i32.const 2064) (i32.const 7))
    (call $put_bytes (global.get $enc) (i32.const 17))
    (call $putc (i32.const 10))
    (call $put_bytes (i32.const 2096) (i32.const 35))
    (call $put_bytes (global.get $dec) (i32.const 17))
    (call $putc (i32.const 10))
    (call $flush)))
