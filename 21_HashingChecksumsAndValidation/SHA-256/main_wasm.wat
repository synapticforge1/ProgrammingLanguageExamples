;; Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
;; Transliterated from main_java.java (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Hand-written SHA-256 for one 64-byte block (messages up to 55 bytes), output through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   256..511 round constants K (64 x i32)
  ;;   512..543 hash state H (8 x i32)
  ;;   768..1023 message schedule W (64 x i32)
  ;;   1024..1087 the padded block      2048.. the message text
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $msg_len i32 (i32.const 12))

  (data (i32.const 256) "\98\2f\8a\42" "\91\44\37\71" "\cf\fb\c0\b5" "\a5\db\b5\e9" "\5b\c2\56\39" "\f1\11\f1\59" "\a4\82\3f\92" "\d5\5e\1c\ab" "\98\aa\07\d8" "\01\5b\83\12" "\be\85\31\24" "\c3\7d\0c\55" "\74\5d\be\72" "\fe\b1\de\80" "\a7\06\dc\9b" "\74\f1\9b\c1" "\c1\69\9b\e4" "\86\47\be\ef" "\c6\9d\c1\0f" "\cc\a1\0c\24" "\6f\2c\e9\2d" "\aa\84\74\4a" "\dc\a9\b0\5c" "\da\88\f9\76" "\52\51\3e\98" "\6d\c6\31\a8" "\c8\27\03\b0" "\c7\7f\59\bf" "\f3\0b\e0\c6" "\47\91\a7\d5" "\51\63\ca\06" "\67\29\29\14" "\85\0a\b7\27" "\38\21\1b\2e" "\fc\6d\2c\4d" "\13\0d\38\53" "\54\73\0a\65" "\bb\0a\6a\76" "\2e\c9\c2\81" "\85\2c\72\92" "\a1\e8\bf\a2" "\4b\66\1a\a8" "\70\8b\4b\c2" "\a3\51\6c\c7" "\19\e8\92\d1" "\24\06\99\d6" "\85\35\0e\f4" "\70\a0\6a\10" "\16\c1\a4\19" "\08\6c\37\1e" "\4c\77\48\27" "\b5\bc\b0\34" "\b3\0c\1c\39" "\4a\aa\d8\4e" "\4f\ca\9c\5b" "\f3\6f\2e\68" "\ee\82\8f\74" "\6f\63\a5\78" "\14\78\c8\84" "\08\02\c7\8c" "\fa\ff\be\90" "\eb\6c\50\a4" "\f7\a3\f9\be" "\f2\78\71\c6" )
  (data (i32.const 512) "\67\e6\09\6a" "\85\ae\67\bb" "\72\f3\6e\3c" "\3a\f5\4f\a5" "\7f\52\0e\51" "\8c\68\05\9b" "\ab\d9\83\1f" "\19\cd\e0\5b" )
  (data (i32.const 2048) "Rosetta code")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print one nibble as a lowercase hex digit
  (func $put_nibble (param $n i32)
    (call $putc
      (select
        (i32.add (local.get $n) (i32.const 48))
        (i32.add (local.get $n) (i32.const 87))
        (i32.lt_u (local.get $n) (i32.const 10)))))

  ;; print a 32-bit word as 8 hex digits
  (func $put_hex (param $v i32) (local $s i32)
    (local.set $s (i32.const 28))
    (loop $next
      (call $put_nibble (i32.and (i32.shr_u (local.get $v) (local.get $s)) (i32.const 15)))
      (local.set $s (i32.sub (local.get $s) (i32.const 4)))
      (br_if $next (i32.ge_s (local.get $s) (i32.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $k (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2)))))
  (func $h (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))))
  (func $w (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 768) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set_w (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 768) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; sigma0..sigma3 of the Java version, split into four functions
  (func $s0 (param $x i32) (result i32)
    (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 2)) (i32.rotr (local.get $x) (i32.const 13)))
             (i32.rotr (local.get $x) (i32.const 22))))
  (func $s1 (param $x i32) (result i32)
    (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 6)) (i32.rotr (local.get $x) (i32.const 11)))
             (i32.rotr (local.get $x) (i32.const 25))))
  (func $s2 (param $x i32) (result i32)
    (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 7)) (i32.rotr (local.get $x) (i32.const 18)))
             (i32.shr_u (local.get $x) (i32.const 3))))
  (func $s3 (param $x i32) (result i32)
    (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 17)) (i32.rotr (local.get $x) (i32.const 19)))
             (i32.shr_u (local.get $x) (i32.const 10))))

  ;; copy the message, append 0x80, zeros (memory starts zeroed) and the bit length
  (func $pad (local $i i32)
    (loop $copy
      (i32.store8 (i32.add (i32.const 1024) (local.get $i))
        (i32.load8_u (i32.add (i32.const 2048) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $copy (i32.lt_u (local.get $i) (global.get $msg_len))))
    (i32.store8 (i32.add (i32.const 1024) (global.get $msg_len)) (i32.const 128))
    (i32.store8 (i32.const 1087) (i32.shl (global.get $msg_len) (i32.const 3))))

  (func $compress
    (local $j i32) (local $a i32) (local $b i32) (local $c i32) (local $d i32)
    (local $e i32) (local $f i32) (local $g i32) (local $hh i32) (local $t i32) (local $tt i32)
    ;; words 0..15: big-endian from the block
    (loop $load
      (call $set_w (local.get $j)
        (i32.or
          (i32.or
            (i32.shl (i32.load8_u (i32.add (i32.const 1024) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 24))
            (i32.shl (i32.load8_u (i32.add (i32.const 1025) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 16)))
          (i32.or
            (i32.shl (i32.load8_u (i32.add (i32.const 1026) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 8))
            (i32.load8_u (i32.add (i32.const 1027) (i32.shl (local.get $j) (i32.const 2)))))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $load (i32.lt_u (local.get $j) (i32.const 16))))
    ;; words 16..63
    (loop $expand
      (call $set_w (local.get $j)
        (i32.add
          (i32.add (call $s3 (call $w (i32.sub (local.get $j) (i32.const 2))))
                   (call $w (i32.sub (local.get $j) (i32.const 7))))
          (i32.add (call $s2 (call $w (i32.sub (local.get $j) (i32.const 15))))
                   (call $w (i32.sub (local.get $j) (i32.const 16))))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $expand (i32.lt_u (local.get $j) (i32.const 64))))
    (local.set $a (call $h (i32.const 0))) (local.set $b (call $h (i32.const 1)))
    (local.set $c (call $h (i32.const 2))) (local.set $d (call $h (i32.const 3)))
    (local.set $e (call $h (i32.const 4))) (local.set $f (call $h (i32.const 5)))
    (local.set $g (call $h (i32.const 6))) (local.set $hh (call $h (i32.const 7)))
    (local.set $j (i32.const 0))
    (loop $round
      ;; t = h + S1(e) + ch(e,f,g) + K[j] + W[j]
      (local.set $t
        (i32.add
          (i32.add (i32.add (local.get $hh) (call $s1 (local.get $e)))
                   (i32.xor (i32.and (local.get $e) (local.get $f))
                            (i32.and (i32.xor (local.get $e) (i32.const -1)) (local.get $g))))
          (i32.add (call $k (local.get $j)) (call $w (local.get $j)))))
      ;; tt = S0(a) + maj(a,b,c)
      (local.set $tt
        (i32.add (call $s0 (local.get $a))
          (i32.xor (i32.xor (i32.and (local.get $a) (local.get $b)) (i32.and (local.get $a) (local.get $c)))
                   (i32.and (local.get $b) (local.get $c)))))
      (local.set $hh (local.get $g)) (local.set $g (local.get $f)) (local.set $f (local.get $e))
      (local.set $e (i32.add (local.get $d) (local.get $t)))
      (local.set $d (local.get $c)) (local.set $c (local.get $b)) (local.set $b (local.get $a))
      (local.set $a (i32.add (local.get $t) (local.get $tt)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $round (i32.lt_u (local.get $j) (i32.const 64))))
    (i32.store (i32.const 512) (i32.add (call $h (i32.const 0)) (local.get $a)))
    (i32.store (i32.const 516) (i32.add (call $h (i32.const 1)) (local.get $b)))
    (i32.store (i32.const 520) (i32.add (call $h (i32.const 2)) (local.get $c)))
    (i32.store (i32.const 524) (i32.add (call $h (i32.const 3)) (local.get $d)))
    (i32.store (i32.const 528) (i32.add (call $h (i32.const 4)) (local.get $e)))
    (i32.store (i32.const 532) (i32.add (call $h (i32.const 5)) (local.get $f)))
    (i32.store (i32.const 536) (i32.add (call $h (i32.const 6)) (local.get $g)))
    (i32.store (i32.const 540) (i32.add (call $h (i32.const 7)) (local.get $hh))))

  (func $main (export "_start") (local $i i32)
    (call $pad)
    (call $compress)
    (loop $print
      (call $put_hex (call $h (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $print (i32.lt_u (local.get $i) (i32.const 8))))
    (call $putc (i32.const 10))
    (call $flush))
)
