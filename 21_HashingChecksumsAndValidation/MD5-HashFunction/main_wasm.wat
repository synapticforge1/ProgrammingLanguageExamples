;; Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Hand-written MD5 for a message shorter than 56 bytes (one 64-byte block), as RFC 1321 describes it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..31   the digest (4 little-endian words)
  ;;   1024..1087  the padded message block (the text is stored at its start)
  ;;   2048..2303  K table: floor(abs(sin(i + 1)) * 2^32), 64 little-endian words
  ;;   2304..2367  shift amounts, one byte per step
  ;;   3000..   labels        4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $block i32 (i32.const 1024))
  (global $ktab i32 (i32.const 2048))
  (global $stab i32 (i32.const 2304))
  (global $digest i32 (i32.const 16))

  ;; "Hello, World!" (13 bytes)
  (data (i32.const 1024) "Hello, World!")
  (data (i32.const 3000) "Original Text: ")
  (data (i32.const 3016) "MD5 Hash:      ")
  (data (i32.const 2048)
    "\78\a4\6a\d7\56\b7\c7\e8\db\70\20\24\ee\ce\bd\c1"
    "\af\0f\7c\f5\2a\c6\87\47\13\46\30\a8\01\95\46\fd"
    "\d8\98\80\69\af\f7\44\8b\b1\5b\ff\ff\be\d7\5c\89"
    "\22\11\90\6b\93\71\98\fd\8e\43\79\a6\21\08\b4\49"
    "\62\25\1e\f6\40\b3\40\c0\51\5a\5e\26\aa\c7\b6\e9"
    "\5d\10\2f\d6\53\14\44\02\81\e6\a1\d8\c8\fb\d3\e7"
    "\e6\cd\e1\21\d6\07\37\c3\87\0d\d5\f4\ed\14\5a\45"
    "\05\e9\e3\a9\f8\a3\ef\fc\d9\02\6f\67\8a\4c\2a\8d"
    "\42\39\fa\ff\81\f6\71\87\22\61\9d\6d\0c\38\e5\fd"
    "\44\ea\be\a4\a9\cf\de\4b\60\4b\bb\f6\70\bc\bf\be"
    "\c6\7e\9b\28\fa\27\a1\ea\85\30\ef\d4\05\1d\88\04"
    "\39\d0\d4\d9\e5\99\db\e6\f8\7c\a2\1f\65\56\ac\c4"
    "\44\22\29\f4\97\ff\2a\43\a7\23\94\ab\39\a0\93\fc"
    "\c3\59\5b\65\92\cc\0c\8f\7d\f4\ef\ff\d1\5d\84\85"
    "\4f\7e\a8\6f\e0\e6\2c\fe\14\43\01\a3\a1\11\08\4e"
    "\82\7e\53\f7\35\f2\3a\bd\bb\d2\d7\2a\91\d3\86\eb")
  (data (i32.const 2304)
    "\07\0c\11\16\07\0c\11\16\07\0c\11\16\07\0c\11\16"
    "\05\09\0e\14\05\09\0e\14\05\09\0e\14\05\09\0e\14"
    "\04\0b\10\17\04\0b\10\17\04\0b\10\17\04\0b\10\17"
    "\06\0a\0f\15\06\0a\0f\15\06\0a\0f\15\06\0a\0f\15")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_hex_digit (param $v i32)
    (call $putc
      (select
        (i32.add (local.get $v) (i32.const 48))
        (i32.add (local.get $v) (i32.const 87))
        (i32.lt_u (local.get $v) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- MD5 of the $len bytes stored at $block (len < 56); digest goes to $digest ----
  (func $md5 (param $len i32)
    (local $a i32) (local $b i32) (local $c i32) (local $d i32)
    (local $i i32) (local $f i32) (local $g i32) (local $round i32) (local $t i32)
    (i32.store8 (i32.add (global.get $block) (local.get $len)) (i32.const 0x80))
    (i32.store (i32.add (global.get $block) (i32.const 56)) (i32.shl (local.get $len) (i32.const 3)))
    (local.set $a (i32.const 0x67452301))
    (local.set $b (i32.const 0xefcdab89))
    (local.set $c (i32.const 0x98badcfe))
    (local.set $d (i32.const 0x10325476))
    (loop $step
      (local.set $round (i32.shr_u (local.get $i) (i32.const 4)))
      (if (i32.eq (local.get $round) (i32.const 0))
        (then
          (local.set $f (i32.or (i32.and (local.get $b) (local.get $c))
                                (i32.and (i32.xor (local.get $b) (i32.const -1)) (local.get $d))))
          (local.set $g (local.get $i))))
      (if (i32.eq (local.get $round) (i32.const 1))
        (then
          (local.set $f (i32.or (i32.and (local.get $d) (local.get $b))
                                (i32.and (i32.xor (local.get $d) (i32.const -1)) (local.get $c))))
          (local.set $g (i32.and (i32.add (i32.mul (local.get $i) (i32.const 5)) (i32.const 1)) (i32.const 15)))))
      (if (i32.eq (local.get $round) (i32.const 2))
        (then
          (local.set $f (i32.xor (i32.xor (local.get $b) (local.get $c)) (local.get $d)))
          (local.set $g (i32.and (i32.add (i32.mul (local.get $i) (i32.const 3)) (i32.const 5)) (i32.const 15)))))
      (if (i32.eq (local.get $round) (i32.const 3))
        (then
          (local.set $f (i32.xor (local.get $c)
                                 (i32.or (local.get $b) (i32.xor (local.get $d) (i32.const -1)))))
          (local.set $g (i32.and (i32.mul (local.get $i) (i32.const 7)) (i32.const 15)))))
      ;; f = a + f + K[i] + M[g]
      (local.set $f
        (i32.add
          (i32.add (local.get $a) (local.get $f))
          (i32.add
            (i32.load (i32.add (global.get $ktab) (i32.shl (local.get $i) (i32.const 2))))
            (i32.load (i32.add (global.get $block) (i32.shl (local.get $g) (i32.const 2)))))))
      (local.set $a (local.get $d))
      (local.set $d (local.get $c))
      (local.set $c (local.get $b))
      (local.set $b
        (i32.add (local.get $b)
          (i32.rotl (local.get $f)
            (i32.load8_u (i32.add (global.get $stab) (local.get $i))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $step (i32.lt_u (local.get $i) (i32.const 64))))
    (i32.store (global.get $digest) (i32.add (local.get $a) (i32.const 0x67452301)))
    (i32.store (i32.add (global.get $digest) (i32.const 4)) (i32.add (local.get $b) (i32.const 0xefcdab89)))
    (i32.store (i32.add (global.get $digest) (i32.const 8)) (i32.add (local.get $c) (i32.const 0x98badcfe)))
    (i32.store (i32.add (global.get $digest) (i32.const 12)) (i32.add (local.get $d) (i32.const 0x10325476))))

  (func $main (export "_start") (local $i i32) (local $byte i32)
    (call $md5 (i32.const 13))
    (call $put_mem (i32.const 3000) (i32.const 15))
    (call $put_mem (global.get $block) (i32.const 13))
    (call $putc (i32.const 10))
    (call $put_mem (i32.const 3016) (i32.const 15))
    (loop $hex
      (local.set $byte (i32.load8_u (i32.add (global.get $digest) (local.get $i))))
      (call $put_hex_digit (i32.shr_u (local.get $byte) (i32.const 4)))
      (call $put_hex_digit (i32.and (local.get $byte) (i32.const 15)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $hex (i32.lt_u (local.get $i) (i32.const 16))))
    (call $putc (i32.const 10))
    (call $flush))
)
