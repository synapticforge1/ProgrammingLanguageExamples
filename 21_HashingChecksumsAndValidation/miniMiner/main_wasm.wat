;; Original example from this collection (not a Rosetta Code task): miniMiner
;; Transliterated from main_py.py. WebAssembly has no SHA-256, so it is written by hand (one block per message).
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024     the 64 SHA-256 round constants (i32, little-endian)
  ;;   2048     message block (64 bytes)       2176  message schedule w[64] (i32)
  ;;   2464     first hash (32 bytes)          2500  final hash (32 bytes)
  ;;   2560     input text "Rosetta code" + nonce (64 bytes)
  ;;   3000     "Rosetta code"                 3040  difficulty "000000"
  ;;   3072..   fixed output lines
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "\98\2f\8a\42\91\44\37\71\cf\fb\c0\b5\a5\db\b5\e9\5b\c2\56\39\f1\11\f1\59\a4\82\3f\92\d5\5e\1c\ab\98\aa\07\d8\01\5b\83\12\be\85\31\24\c3\7d\0c\55\74\5d\be\72\fe\b1\de\80\a7\06\dc\9b\74\f1\9b\c1\c1\69\9b\e4\86\47\be\ef\c6\9d\c1\0f\cc\a1\0c\24\6f\2c\e9\2d\aa\84\74\4a\dc\a9\b0\5c\da\88\f9\76\52\51\3e\98\6d\c6\31\a8\c8\27\03\b0\c7\7f\59\bf\f3\0b\e0\c6\47\91\a7\d5\51\63\ca\06\67\29\29\14\85\0a\b7\27\38\21\1b\2e\fc\6d\2c\4d\13\0d\38\53\54\73\0a\65\bb\0a\6a\76\2e\c9\c2\81\85\2c\72\92\a1\e8\bf\a2\4b\66\1a\a8\70\8b\4b\c2\a3\51\6c\c7\19\e8\92\d1\24\06\99\d6\85\35\0e\f4\70\a0\6a\10\16\c1\a4\19\08\6c\37\1e\4c\77\48\27\b5\bc\b0\34\b3\0c\1c\39\4a\aa\d8\4e\4f\ca\9c\5b\f3\6f\2e\68\ee\82\8f\74\6f\63\a5\78\14\78\c8\84\08\02\c7\8c\fa\ff\be\90\eb\6c\50\a4\f7\a3\f9\be\f2\78\71\c6")
  (data (i32.const 3000) "Rosetta code")
  (data (i32.const 3040) "000000")
  (data (i32.const 3072) "Starting PASS 1: Even numbers only...\0a")                      ;; 38 bytes
  (data (i32.const 3120) "Even Pass failed. Starting PASS 2: Odd numbers only...\0a")     ;; 55 bytes
  (data (i32.const 3200) "Success! Found in Even Pass. Nonce: ")                           ;; 36 bytes
  (data (i32.const 3250) "Success! Found in Odd Pass. Nonce: ")                            ;; 35 bytes
  (data (i32.const 3300) "No hash found within the range 0-")                              ;; 33 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- SHA-256 of a message of at most 55 bytes (a single block): $sha256 src len dst ----
  (func $be32 (param $p i32) (result i32)
    (i32.or
      (i32.or (i32.shl (i32.load8_u (local.get $p)) (i32.const 24))
              (i32.shl (i32.load8_u (i32.add (local.get $p) (i32.const 1))) (i32.const 16)))
      (i32.or (i32.shl (i32.load8_u (i32.add (local.get $p) (i32.const 2))) (i32.const 8))
              (i32.load8_u (i32.add (local.get $p) (i32.const 3))))))

  (func $put_be32 (param $p i32) (param $x i32)
    (i32.store8 (local.get $p) (i32.shr_u (local.get $x) (i32.const 24)))
    (i32.store8 (i32.add (local.get $p) (i32.const 1)) (i32.shr_u (local.get $x) (i32.const 16)))
    (i32.store8 (i32.add (local.get $p) (i32.const 2)) (i32.shr_u (local.get $x) (i32.const 8)))
    (i32.store8 (i32.add (local.get $p) (i32.const 3)) (local.get $x)))

  (func $sha256 (param $src i32) (param $len i32) (param $dst i32)
    (local $i i32) (local $w15 i32) (local $w2 i32) (local $s0 i32) (local $s1 i32)
    (local $a i32) (local $b i32) (local $c i32) (local $d i32)
    (local $e i32) (local $f i32) (local $g i32) (local $h i32)
    (local $t1 i32) (local $t2 i32) (local $bits i32)
    ;; clear the block, copy the message, append 0x80 and the bit length
    (local.set $i (i32.const 0))
    (loop $clr
      (i32.store (i32.add (i32.const 2048) (local.get $i)) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 4)))
      (br_if $clr (i32.lt_u (local.get $i) (i32.const 64))))
    (local.set $i (i32.const 0))
    (block $cdone
      (loop $copy
        (br_if $cdone (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (i32.add (i32.const 2048) (local.get $i))
          (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (i32.store8 (i32.add (i32.const 2048) (local.get $len)) (i32.const 128))
    (local.set $bits (i32.shl (local.get $len) (i32.const 3)))
    (i32.store8 (i32.const 2111) (local.get $bits))
    (i32.store8 (i32.const 2110) (i32.shr_u (local.get $bits) (i32.const 8)))
    ;; message schedule
    (local.set $i (i32.const 0))
    (loop $ld
      (i32.store (i32.add (i32.const 2176) (i32.shl (local.get $i) (i32.const 2)))
        (call $be32 (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ld (i32.lt_u (local.get $i) (i32.const 16))))
    (loop $ext
      (local.set $w15 (i32.load (i32.add (i32.const 2176) (i32.shl (i32.sub (local.get $i) (i32.const 15)) (i32.const 2)))))
      (local.set $w2 (i32.load (i32.add (i32.const 2176) (i32.shl (i32.sub (local.get $i) (i32.const 2)) (i32.const 2)))))
      (local.set $s0 (i32.xor (i32.xor (i32.rotr (local.get $w15) (i32.const 7)) (i32.rotr (local.get $w15) (i32.const 18)))
                              (i32.shr_u (local.get $w15) (i32.const 3))))
      (local.set $s1 (i32.xor (i32.xor (i32.rotr (local.get $w2) (i32.const 17)) (i32.rotr (local.get $w2) (i32.const 19)))
                              (i32.shr_u (local.get $w2) (i32.const 10))))
      (i32.store (i32.add (i32.const 2176) (i32.shl (local.get $i) (i32.const 2)))
        (i32.add
          (i32.add (i32.load (i32.add (i32.const 2176) (i32.shl (i32.sub (local.get $i) (i32.const 16)) (i32.const 2)))) (local.get $s0))
          (i32.add (i32.load (i32.add (i32.const 2176) (i32.shl (i32.sub (local.get $i) (i32.const 7)) (i32.const 2)))) (local.get $s1))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ext (i32.lt_u (local.get $i) (i32.const 64))))
    ;; compression
    (local.set $a (i32.const 0x6a09e667)) (local.set $b (i32.const 0xbb67ae85))
    (local.set $c (i32.const 0x3c6ef372)) (local.set $d (i32.const 0xa54ff53a))
    (local.set $e (i32.const 0x510e527f)) (local.set $f (i32.const 0x9b05688c))
    (local.set $g (i32.const 0x1f83d9ab)) (local.set $h (i32.const 0x5be0cd19))
    (local.set $i (i32.const 0))
    (loop $round
      (local.set $s1 (i32.xor (i32.xor (i32.rotr (local.get $e) (i32.const 6)) (i32.rotr (local.get $e) (i32.const 11)))
                              (i32.rotr (local.get $e) (i32.const 25))))
      (local.set $t1
        (i32.add
          (i32.add (i32.add (local.get $h) (local.get $s1))
                   (i32.xor (i32.and (local.get $e) (local.get $f))
                            (i32.and (i32.xor (local.get $e) (i32.const -1)) (local.get $g))))
          (i32.add (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))))
                   (i32.load (i32.add (i32.const 2176) (i32.shl (local.get $i) (i32.const 2)))))))
      (local.set $s0 (i32.xor (i32.xor (i32.rotr (local.get $a) (i32.const 2)) (i32.rotr (local.get $a) (i32.const 13)))
                              (i32.rotr (local.get $a) (i32.const 22))))
      (local.set $t2
        (i32.add (local.get $s0)
                 (i32.xor (i32.xor (i32.and (local.get $a) (local.get $b)) (i32.and (local.get $a) (local.get $c)))
                          (i32.and (local.get $b) (local.get $c)))))
      (local.set $h (local.get $g))
      (local.set $g (local.get $f))
      (local.set $f (local.get $e))
      (local.set $e (i32.add (local.get $d) (local.get $t1)))
      (local.set $d (local.get $c))
      (local.set $c (local.get $b))
      (local.set $b (local.get $a))
      (local.set $a (i32.add (local.get $t1) (local.get $t2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $round (i32.lt_u (local.get $i) (i32.const 64))))
    (call $put_be32 (local.get $dst) (i32.add (local.get $a) (i32.const 0x6a09e667)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 4)) (i32.add (local.get $b) (i32.const 0xbb67ae85)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 8)) (i32.add (local.get $c) (i32.const 0x3c6ef372)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 12)) (i32.add (local.get $d) (i32.const 0xa54ff53a)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 16)) (i32.add (local.get $e) (i32.const 0x510e527f)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 20)) (i32.add (local.get $f) (i32.const 0x9b05688c)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 24)) (i32.add (local.get $g) (i32.const 0x1f83d9ab)))
    (call $put_be32 (i32.add (local.get $dst) (i32.const 28)) (i32.add (local.get $h) (i32.const 0x5be0cd19))))

  ;; $build_input nonce -> length: "Rosetta code" followed by the decimal nonce, at 2560
  (func $build_input (param $nonce i32) (result i32)
    (local $i i32) (local $p i32) (local $n i32)
    (local.set $i (i32.const 0))
    (loop $copy
      (i32.store8 (i32.add (i32.const 2560) (local.get $i)) (i32.load8_u (i32.add (i32.const 3000) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $copy (i32.lt_u (local.get $i) (i32.const 12))))
    ;; digits, built backwards in the scratch area at 16..63
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $nonce) (i32.const 10))))
      (local.set $nonce (i32.div_u (local.get $nonce) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $nonce) (i32.const 0))))
    (local.set $n (i32.const 12))
    (loop $emit
      (i32.store8 (i32.add (i32.const 2560) (local.get $n)) (i32.load8_u (local.get $p)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64))))
    (local.get $n))

  ;; $hash_ok: 1 when the hex digest of the final hash starts with the difficulty string (6 characters)
  (func $hash_ok (result i32)
    (local $i i32) (local $b i32) (local $nib i32)
    (loop $cmp
      (local.set $b (i32.load8_u (i32.add (i32.const 2500) (i32.shr_u (local.get $i) (i32.const 1)))))
      (local.set $nib
        (if (result i32) (i32.and (local.get $i) (i32.const 1))
          (then (i32.and (local.get $b) (i32.const 15)))
          (else (i32.shr_u (local.get $b) (i32.const 4)))))
      ;; hex digit character of the nibble
      (if (i32.ne
            (select (i32.add (local.get $nib) (i32.const 48)) (i32.add (local.get $nib) (i32.const 87))
                    (i32.lt_u (local.get $nib) (i32.const 10)))
            (i32.load8_u (i32.add (i32.const 3040) (local.get $i))))
        (then (return (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cmp (i32.lt_u (local.get $i) (i32.const 6))))
    (i32.const 1))

  ;; $mine start step limit -> the nonce, or -1
  (func $mine (param $nonce i32) (param $step i32) (param $limit i32) (result i32)
    (local $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $nonce) (local.get $limit)))
        (local.set $len (call $build_input (local.get $nonce)))
        (call $sha256 (i32.const 2560) (local.get $len) (i32.const 2464))
        (call $sha256 (i32.const 2464) (i32.const 32) (i32.const 2500))
        (if (call $hash_ok) (then (return (local.get $nonce))))
        (local.set $nonce (i32.add (local.get $nonce) (local.get $step)))
        (br $next)))
    (i32.const -1))

  (func $main (export "_start") (local $r i32)
    (call $put_str (i32.const 3072) (i32.const 38))
    (local.set $r (call $mine (i32.const 0) (i32.const 2) (i32.const 13000000)))
    (if (i32.ge_s (local.get $r) (i32.const 0))
      (then
        (call $put_str (i32.const 3200) (i32.const 36))
        (call $put_int (local.get $r))
        (call $putc (i32.const 10))
        (call $flush)
        (return)))
    (call $put_str (i32.const 3120) (i32.const 55))
    (local.set $r (call $mine (i32.const 1) (i32.const 2) (i32.const 13000000)))
    (if (i32.ge_s (local.get $r) (i32.const 0))
      (then
        (call $put_str (i32.const 3250) (i32.const 35))
        (call $put_int (local.get $r))
        (call $putc (i32.const 10))
        (call $flush)
        (return)))
    (call $put_str (i32.const 3300) (i32.const 33))
    (call $put_int (i32.const 13000000))
    (call $putc (i32.const 10))
    (call $flush))
)
