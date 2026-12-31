;; Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution); SHA-256 is written by hand. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: opens rsc/title.png from the preopened directory (fd 3).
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
  ;;   0..7     iovec                    8..11   bytes read / written     12..15  opened fd
  ;;   64..76   "rsc/title.png"          256..511 K constants (64 x i32)  512..767 message schedule W
  ;;   1024..1055 hash state H           1056..1087 initial state IV
  ;;   2048..   output buffer            4096..8191 block digests (32 bytes each, up to 128)
  ;;   8192..9215 current 1024-byte block  12288..12415 padding tail  12544..12607 digest pair
  (global $out (mut i32) (i32.const 2048))

  (data (i32.const 64) "rsc/title.png")
  (data (i32.const 256)
    "\98\2f\8a\42\91\44\37\71\cf\fb\c0\b5\a5\db\b5\e9\5b\c2\56\39\f1\11\f1\59\a4\82\3f\92\d5\5e\1c\ab"
    "\98\aa\07\d8\01\5b\83\12\be\85\31\24\c3\7d\0c\55\74\5d\be\72\fe\b1\de\80\a7\06\dc\9b\74\f1\9b\c1"
    "\c1\69\9b\e4\86\47\be\ef\c6\9d\c1\0f\cc\a1\0c\24\6f\2c\e9\2d\aa\84\74\4a\dc\a9\b0\5c\da\88\f9\76"
    "\52\51\3e\98\6d\c6\31\a8\c8\27\03\b0\c7\7f\59\bf\f3\0b\e0\c6\47\91\a7\d5\51\63\ca\06\67\29\29\14"
    "\85\0a\b7\27\38\21\1b\2e\fc\6d\2c\4d\13\0d\38\53\54\73\0a\65\bb\0a\6a\76\2e\c9\c2\81\85\2c\72\92"
    "\a1\e8\bf\a2\4b\66\1a\a8\70\8b\4b\c2\a3\51\6c\c7\19\e8\92\d1\24\06\99\d6\85\35\0e\f4\70\a0\6a\10"
    "\16\c1\a4\19\08\6c\37\1e\4c\77\48\27\b5\bc\b0\34\b3\0c\1c\39\4a\aa\d8\4e\4f\ca\9c\5b\f3\6f\2e\68"
    "\ee\82\8f\74\6f\63\a5\78\14\78\c8\84\08\02\c7\8c\fa\ff\be\90\eb\6c\50\a4\f7\a3\f9\be\f2\78\71\c6")
  ;; 6a09e667 bb67ae85 3c6ef372 a54ff53a 510e527f 9b05688c 1f83d9ab 5be0cd19
  (data (i32.const 1056)
    "\67\e6\09\6a\85\ae\67\bb\72\f3\6e\3c\3a\f5\4f\a5\7f\52\0e\51\8c\68\05\9b\ab\d9\83\1f\19\cd\e0\5b")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_hex_byte (param $b i32)
    (call $put_nibble (i32.shr_u (local.get $b) (i32.const 4)))
    (call $put_nibble (i32.and (local.get $b) (i32.const 15))))

  (func $put_nibble (param $n i32)
    (call $putc
      (select (i32.add (local.get $n) (i32.const 48))
              (i32.add (local.get $n) (i32.const 87))
              (i32.lt_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 2048))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 2048)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 2048)))

  ;; ---- SHA-256 ----
  ;; big-endian 32-bit load
  (func $be32 (param $p i32) (result i32)
    (i32.or
      (i32.or (i32.shl (i32.load8_u (local.get $p)) (i32.const 24))
              (i32.shl (i32.load8_u offset=1 (local.get $p)) (i32.const 16)))
      (i32.or (i32.shl (i32.load8_u offset=2 (local.get $p)) (i32.const 8))
              (i32.load8_u offset=3 (local.get $p)))))

  (func $w (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))))

  (func $h (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))

  (func $sethash (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; compress one 64-byte block at $p into the state H
  (func $compress (param $p i32)
    (local $i i32) (local $a i32) (local $b i32) (local $c i32) (local $d i32)
    (local $e i32) (local $f i32) (local $g i32) (local $hh i32)
    (local $t1 i32) (local $t2 i32) (local $x i32) (local $y i32)
    ;; message schedule
    (local.set $i (i32.const 0))
    (block $done0
      (loop $l0
        (br_if $done0 (i32.ge_u (local.get $i) (i32.const 16)))
        (i32.store (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))
          (call $be32 (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l0)))
    (block $done1
      (loop $l1
        (br_if $done1 (i32.ge_u (local.get $i) (i32.const 64)))
        (local.set $x (call $w (i32.sub (local.get $i) (i32.const 15))))
        (local.set $y (call $w (i32.sub (local.get $i) (i32.const 2))))
        (i32.store (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))
          (i32.add
            (i32.add (call $w (i32.sub (local.get $i) (i32.const 16)))
                     (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 7))
                                       (i32.rotr (local.get $x) (i32.const 18)))
                              (i32.shr_u (local.get $x) (i32.const 3))))
            (i32.add (call $w (i32.sub (local.get $i) (i32.const 7)))
                     (i32.xor (i32.xor (i32.rotr (local.get $y) (i32.const 17))
                                       (i32.rotr (local.get $y) (i32.const 19)))
                              (i32.shr_u (local.get $y) (i32.const 10))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    ;; rounds
    (local.set $a (call $h (i32.const 0))) (local.set $b (call $h (i32.const 1)))
    (local.set $c (call $h (i32.const 2))) (local.set $d (call $h (i32.const 3)))
    (local.set $e (call $h (i32.const 4))) (local.set $f (call $h (i32.const 5)))
    (local.set $g (call $h (i32.const 6))) (local.set $hh (call $h (i32.const 7)))
    (local.set $i (i32.const 0))
    (block $done2
      (loop $l2
        (br_if $done2 (i32.ge_u (local.get $i) (i32.const 64)))
        (local.set $t1
          (i32.add
            (i32.add
              (i32.add (local.get $hh)
                       (i32.xor (i32.xor (i32.rotr (local.get $e) (i32.const 6))
                                         (i32.rotr (local.get $e) (i32.const 11)))
                                (i32.rotr (local.get $e) (i32.const 25))))
              (i32.xor (i32.and (local.get $e) (local.get $f))
                       (i32.and (i32.xor (local.get $e) (i32.const -1)) (local.get $g))))
            (i32.add (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2))))
                     (call $w (local.get $i)))))
        (local.set $t2
          (i32.add
            (i32.xor (i32.xor (i32.rotr (local.get $a) (i32.const 2))
                              (i32.rotr (local.get $a) (i32.const 13)))
                     (i32.rotr (local.get $a) (i32.const 22)))
            (i32.xor (i32.xor (i32.and (local.get $a) (local.get $b))
                              (i32.and (local.get $a) (local.get $c)))
                     (i32.and (local.get $b) (local.get $c)))))
        (local.set $hh (local.get $g))
        (local.set $g (local.get $f))
        (local.set $f (local.get $e))
        (local.set $e (i32.add (local.get $d) (local.get $t1)))
        (local.set $d (local.get $c))
        (local.set $c (local.get $b))
        (local.set $b (local.get $a))
        (local.set $a (i32.add (local.get $t1) (local.get $t2)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
    (call $sethash (i32.const 0) (i32.add (call $h (i32.const 0)) (local.get $a)))
    (call $sethash (i32.const 1) (i32.add (call $h (i32.const 1)) (local.get $b)))
    (call $sethash (i32.const 2) (i32.add (call $h (i32.const 2)) (local.get $c)))
    (call $sethash (i32.const 3) (i32.add (call $h (i32.const 3)) (local.get $d)))
    (call $sethash (i32.const 4) (i32.add (call $h (i32.const 4)) (local.get $e)))
    (call $sethash (i32.const 5) (i32.add (call $h (i32.const 5)) (local.get $f)))
    (call $sethash (i32.const 6) (i32.add (call $h (i32.const 6)) (local.get $g)))
    (call $sethash (i32.const 7) (i32.add (call $h (i32.const 7)) (local.get $hh))))

  ;; SHA-256 of $len bytes at $ptr; the 32-byte digest goes to $out_ptr
  (func $sha256 (param $ptr i32) (param $len i32) (param $out_ptr i32)
    (local $full i32) (local $b i32) (local $rest i32) (local $tl i32) (local $bits i32) (local $i i32) (local $v i32)
    (memory.copy (i32.const 1024) (i32.const 1056) (i32.const 32))
    (local.set $full (i32.shr_u (local.get $len) (i32.const 6)))
    (block $done
      (loop $blocks
        (br_if $done (i32.ge_u (local.get $b) (local.get $full)))
        (call $compress (i32.add (local.get $ptr) (i32.shl (local.get $b) (i32.const 6))))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $blocks)))
    (local.set $rest (i32.and (local.get $len) (i32.const 63)))
    (memory.fill (i32.const 12288) (i32.const 0) (i32.const 128))
    (memory.copy (i32.const 12288)
                 (i32.add (local.get $ptr) (i32.shl (local.get $full) (i32.const 6)))
                 (local.get $rest))
    (i32.store8 (i32.add (i32.const 12288) (local.get $rest)) (i32.const 128))
    (local.set $tl (select (i32.const 64) (i32.const 128) (i32.lt_u (local.get $rest) (i32.const 56))))
    ;; bit length (fits in 32 bits here), big-endian in the last 4 of the final 8 bytes
    (local.set $bits (i32.shl (local.get $len) (i32.const 3)))
    (local.set $i (i32.add (i32.const 12288) (local.get $tl)))
    (i32.store8 (i32.sub (local.get $i) (i32.const 4)) (i32.shr_u (local.get $bits) (i32.const 24)))
    (i32.store8 (i32.sub (local.get $i) (i32.const 3)) (i32.shr_u (local.get $bits) (i32.const 16)))
    (i32.store8 (i32.sub (local.get $i) (i32.const 2)) (i32.shr_u (local.get $bits) (i32.const 8)))
    (i32.store8 (i32.sub (local.get $i) (i32.const 1)) (local.get $bits))
    (call $compress (i32.const 12288))
    (if (i32.eq (local.get $tl) (i32.const 128))
      (then (call $compress (i32.const 12352))))
    ;; digest, big-endian
    (local.set $i (i32.const 0))
    (block $done2
      (loop $words
        (br_if $done2 (i32.ge_u (local.get $i) (i32.const 8)))
        (local.set $v (call $h (local.get $i)))
        (i32.store8 (i32.add (local.get $out_ptr) (i32.shl (local.get $i) (i32.const 2)))
                    (i32.shr_u (local.get $v) (i32.const 24)))
        (i32.store8 offset=1 (i32.add (local.get $out_ptr) (i32.shl (local.get $i) (i32.const 2)))
                    (i32.shr_u (local.get $v) (i32.const 16)))
        (i32.store8 offset=2 (i32.add (local.get $out_ptr) (i32.shl (local.get $i) (i32.const 2)))
                    (i32.shr_u (local.get $v) (i32.const 8)))
        (i32.store8 offset=3 (i32.add (local.get $out_ptr) (i32.shl (local.get $i) (i32.const 2)))
                    (local.get $v))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $words))))

  ;; ---- the Merkle tree ----
  (func (export "_start")
    (local $fd i32) (local $count i32) (local $filled i32) (local $n i32)
    (local $i i32) (local $j i32)
    ;; open rsc/title.png in the preopened directory (fd 3), read-only
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 64) (i32.const 13)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return)))
    (local.set $fd (i32.load (i32.const 12)))
    ;; leaf hashes: SHA-256 of each 1024-byte block
    (block $eof
      (loop $next_block
        (local.set $filled (i32.const 0))
        (block $full
          (loop $fill
            (i32.store (i32.const 0) (i32.add (i32.const 8192) (local.get $filled)))
            (i32.store (i32.const 4) (i32.sub (i32.const 1024) (local.get $filled)))
            (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
            (local.set $n (i32.load (i32.const 8)))
            (br_if $full (i32.eqz (local.get $n)))
            (local.set $filled (i32.add (local.get $filled) (local.get $n)))
            (br_if $fill (i32.lt_u (local.get $filled) (i32.const 1024)))))
        (br_if $eof (i32.eqz (local.get $filled)))
        (call $sha256 (i32.const 8192) (local.get $filled)
          (i32.add (i32.const 4096) (i32.shl (local.get $count) (i32.const 5))))
        (local.set $count (i32.add (local.get $count) (i32.const 1)))
        (br $next_block)))
    (drop (call $fd_close (local.get $fd)))
    (if (i32.eqz (local.get $count)) (then (return)))
    ;; pair up neighbours; an odd last node is promoted unchanged
    (block $root
      (loop $level
        (br_if $root (i32.le_u (local.get $count) (i32.const 1)))
        (local.set $i (i32.const 0))
        (local.set $j (i32.const 0))
        (block $level_done
          (loop $pairs
            (br_if $level_done (i32.ge_u (local.get $i) (local.get $count)))
            (if (i32.lt_u (i32.add (local.get $i) (i32.const 1)) (local.get $count))
              (then
                (memory.copy (i32.const 12544)
                             (i32.add (i32.const 4096) (i32.shl (local.get $i) (i32.const 5)))
                             (i32.const 64))
                (call $sha256 (i32.const 12544) (i32.const 64)
                  (i32.add (i32.const 4096) (i32.shl (local.get $j) (i32.const 5)))))
              (else
                (memory.copy (i32.add (i32.const 4096) (i32.shl (local.get $j) (i32.const 5)))
                             (i32.add (i32.const 4096) (i32.shl (local.get $i) (i32.const 5)))
                             (i32.const 32))))
            (local.set $i (i32.add (local.get $i) (i32.const 2)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $pairs)))
        (local.set $count (local.get $j))
        (br $level)))
    ;; print the root as lowercase hex
    (local.set $i (i32.const 0))
    (block $printed
      (loop $hex
        (br_if $printed (i32.ge_u (local.get $i) (i32.const 32)))
        (call $put_hex_byte (i32.load8_u (i32.add (i32.const 4096) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $hex)))
    (call $putc (i32.const 10))
    (call $flush)))
