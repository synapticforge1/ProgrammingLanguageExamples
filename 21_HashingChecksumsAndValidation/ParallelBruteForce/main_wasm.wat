;; Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WASI preview 1 has no threads, so this version runs sequentially through all 26^5 passwords.
;; SHA-256 is hand-written (one block per 5-letter message), using the i32.rotr instruction.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write     8..11  bytes-written result
  ;;   1024..1215  the three hashes as text (64 bytes each, task order)
  ;;   1280..1375  the three hashes as 8 words each (parsed at start)
  ;;   1400..1423  found passwords: 8 bytes per hash (5 letters, a flag byte at +5)
  ;;   1440..1444  the candidate password        1472..1503  digest words
  ;;   2048..2303  the SHA-256 constants K        3072..3327  the message schedule W
  ;;   4096..      output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024)
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad"
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b"
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f")
  (data (i32.const 2048)
    "\98\2f\8a\42" "\91\44\37\71" "\cf\fb\c0\b5" "\a5\db\b5\e9" "\5b\c2\56\39" "\f1\11\f1\59" "\a4\82\3f\92" "\d5\5e\1c\ab"
    "\98\aa\07\d8" "\01\5b\83\12" "\be\85\31\24" "\c3\7d\0c\55" "\74\5d\be\72" "\fe\b1\de\80" "\a7\06\dc\9b" "\74\f1\9b\c1"
    "\c1\69\9b\e4" "\86\47\be\ef" "\c6\9d\c1\0f" "\cc\a1\0c\24" "\6f\2c\e9\2d" "\aa\84\74\4a" "\dc\a9\b0\5c" "\da\88\f9\76"
    "\52\51\3e\98" "\6d\c6\31\a8" "\c8\27\03\b0" "\c7\7f\59\bf" "\f3\0b\e0\c6" "\47\91\a7\d5" "\51\63\ca\06" "\67\29\29\14"
    "\85\0a\b7\27" "\38\21\1b\2e" "\fc\6d\2c\4d" "\13\0d\38\53" "\54\73\0a\65" "\bb\0a\6a\76" "\2e\c9\c2\81" "\85\2c\72\92"
    "\a1\e8\bf\a2" "\4b\66\1a\a8" "\70\8b\4b\c2" "\a3\51\6c\c7" "\19\e8\92\d1" "\24\06\99\d6" "\85\35\0e\f4" "\70\a0\6a\10"
    "\16\c1\a4\19" "\08\6c\37\1e" "\4c\77\48\27" "\b5\bc\b0\34" "\b3\0c\1c\39" "\4a\aa\d8\4e" "\4f\ca\9c\5b" "\f3\6f\2e\68"
    "\ee\82\8f\74" "\6f\63\a5\78" "\14\78\c8\84" "\08\02\c7\8c" "\fa\ff\be\90" "\eb\6c\50\a4" "\f7\a3\f9\be" "\f2\78\71\c6")
  (data (i32.const 3000) " => ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- hex text (8 chars) to a word ----
  (func $parse_word (param $p i32) (result i32)
    (local $i i32) (local $v i32) (local $c i32)
    (loop $next
      (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      ;; digit: c - 48; letter a-f: c - 87
      (local.set $v (i32.or (i32.shl (local.get $v) (i32.const 4))
        (select (i32.sub (local.get $c) (i32.const 48)) (i32.sub (local.get $c) (i32.const 87))
          (i32.lt_u (local.get $c) (i32.const 58)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 8))))
    (local.get $v))

  ;; ---- SHA-256 of the 5 bytes at 1440; the 8 digest words go to 1472.. ----
  (func $sha5
    (local $i i32) (local $a i32) (local $b i32) (local $c i32) (local $d i32)
    (local $e i32) (local $f i32) (local $g i32) (local $h i32)
    (local $t1 i32) (local $t2 i32) (local $x i32) (local $y i32) (local $w i32)
    ;; W[0] = b0<<24 | b1<<16 | b2<<8 | b3 ; W[1] = b4<<24 | 0x800000 ; W[2..14] = 0 ; W[15] = 40
    (i32.store (i32.const 3072)
      (i32.or (i32.or (i32.shl (i32.load8_u (i32.const 1440)) (i32.const 24))
                      (i32.shl (i32.load8_u (i32.const 1441)) (i32.const 16)))
              (i32.or (i32.shl (i32.load8_u (i32.const 1442)) (i32.const 8))
                      (i32.load8_u (i32.const 1443)))))
    (i32.store (i32.const 3076)
      (i32.or (i32.shl (i32.load8_u (i32.const 1444)) (i32.const 24)) (i32.const 0x800000)))
    (local.set $i (i32.const 2))
    (loop $zero
      (i32.store (i32.add (i32.const 3072) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $zero (i32.lt_u (local.get $i) (i32.const 15))))
    (i32.store (i32.const 3132) (i32.const 40))
    ;; message schedule
    (local.set $i (i32.const 16))
    (loop $sched
      (local.set $x (i32.load (i32.add (i32.const 3072) (i32.shl (i32.sub (local.get $i) (i32.const 15)) (i32.const 2)))))
      (local.set $y (i32.load (i32.add (i32.const 3072) (i32.shl (i32.sub (local.get $i) (i32.const 2)) (i32.const 2)))))
      (i32.store (i32.add (i32.const 3072) (i32.shl (local.get $i) (i32.const 2)))
        (i32.add
          (i32.add
            (i32.load (i32.add (i32.const 3072) (i32.shl (i32.sub (local.get $i) (i32.const 16)) (i32.const 2))))
            (i32.xor (i32.xor (i32.rotr (local.get $x) (i32.const 7)) (i32.rotr (local.get $x) (i32.const 18)))
                     (i32.shr_u (local.get $x) (i32.const 3))))
          (i32.add
            (i32.load (i32.add (i32.const 3072) (i32.shl (i32.sub (local.get $i) (i32.const 7)) (i32.const 2))))
            (i32.xor (i32.xor (i32.rotr (local.get $y) (i32.const 17)) (i32.rotr (local.get $y) (i32.const 19)))
                     (i32.shr_u (local.get $y) (i32.const 10))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $sched (i32.lt_u (local.get $i) (i32.const 64))))
    ;; compression
    (local.set $a (i32.const 0x6a09e667)) (local.set $b (i32.const 0xbb67ae85))
    (local.set $c (i32.const 0x3c6ef372)) (local.set $d (i32.const 0xa54ff53a))
    (local.set $e (i32.const 0x510e527f)) (local.set $f (i32.const 0x9b05688c))
    (local.set $g (i32.const 0x1f83d9ab)) (local.set $h (i32.const 0x5be0cd19))
    (local.set $i (i32.const 0))
    (loop $round
      (local.set $w (i32.shl (local.get $i) (i32.const 2)))
      ;; t1 = h + S1(e) + ch(e,f,g) + K[i] + W[i]
      (local.set $t1
        (i32.add
          (i32.add
            (i32.add (local.get $h)
              (i32.xor (i32.xor (i32.rotr (local.get $e) (i32.const 6)) (i32.rotr (local.get $e) (i32.const 11)))
                       (i32.rotr (local.get $e) (i32.const 25))))
            (i32.xor (i32.and (local.get $e) (local.get $f))
                     (i32.and (i32.xor (local.get $e) (i32.const -1)) (local.get $g))))
          (i32.add (i32.load (i32.add (i32.const 2048) (local.get $w)))
                   (i32.load (i32.add (i32.const 3072) (local.get $w))))))
      ;; t2 = S0(a) + maj(a,b,c)
      (local.set $t2
        (i32.add
          (i32.xor (i32.xor (i32.rotr (local.get $a) (i32.const 2)) (i32.rotr (local.get $a) (i32.const 13)))
                   (i32.rotr (local.get $a) (i32.const 22)))
          (i32.xor (i32.xor (i32.and (local.get $a) (local.get $b)) (i32.and (local.get $a) (local.get $c)))
                   (i32.and (local.get $b) (local.get $c)))))
      (local.set $h (local.get $g)) (local.set $g (local.get $f)) (local.set $f (local.get $e))
      (local.set $e (i32.add (local.get $d) (local.get $t1)))
      (local.set $d (local.get $c)) (local.set $c (local.get $b)) (local.set $b (local.get $a))
      (local.set $a (i32.add (local.get $t1) (local.get $t2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $round (i32.lt_u (local.get $i) (i32.const 64))))
    (i32.store (i32.const 1472) (i32.add (local.get $a) (i32.const 0x6a09e667)))
    (i32.store (i32.const 1476) (i32.add (local.get $b) (i32.const 0xbb67ae85)))
    (i32.store (i32.const 1480) (i32.add (local.get $c) (i32.const 0x3c6ef372)))
    (i32.store (i32.const 1484) (i32.add (local.get $d) (i32.const 0xa54ff53a)))
    (i32.store (i32.const 1488) (i32.add (local.get $e) (i32.const 0x510e527f)))
    (i32.store (i32.const 1492) (i32.add (local.get $f) (i32.const 0x9b05688c)))
    (i32.store (i32.const 1496) (i32.add (local.get $g) (i32.const 0x1f83d9ab)))
    (i32.store (i32.const 1500) (i32.add (local.get $h) (i32.const 0x5be0cd19))))

  ;; 1 when the digest at 1472 equals the target words of hash $t
  (func $matches (param $t i32) (result i32)
    (local $i i32) (local $base i32)
    (local.set $base (i32.add (i32.const 1280) (i32.shl (local.get $t) (i32.const 5))))
    (loop $cmp
      (if (i32.ne (i32.load (i32.add (i32.const 1472) (i32.shl (local.get $i) (i32.const 2))))
                  (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))
        (then (return (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cmp (i32.lt_u (local.get $i) (i32.const 8))))
    (i32.const 1))

  (func $copy (param $dst i32) (param $src i32) (param $n i32) (local $i i32)
    (loop $c
      (i32.store8 (i32.add (local.get $dst) (local.get $i)) (i32.load8_u (i32.add (local.get $src) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $c (i32.lt_u (local.get $i) (local.get $n)))))

  (func $main (export "_start")
    (local $t i32) (local $i i32) (local $n i32) (local $m i32) (local $p i32)
    ;; parse the hash texts into words
    (loop $parse
      (i32.store (i32.add (i32.const 1280) (i32.shl (local.get $i) (i32.const 2)))
        (call $parse_word (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $parse (i32.lt_u (local.get $i) (i32.const 24))))
    ;; every password from aaaaa to zzzzz, counting in base 26 (last letter fastest)
    (local.set $n (i32.const 0))
    (loop $all
      (local.set $m (local.get $n))
      (local.set $p (i32.const 4))
      (loop $digits
        (i32.store8 (i32.add (i32.const 1440) (local.get $p))
          (i32.add (i32.const 97) (i32.rem_u (local.get $m) (i32.const 26))))
        (local.set $m (i32.div_u (local.get $m) (i32.const 26)))
        (br_if $digits (i32.ge_s (local.tee $p (i32.sub (local.get $p) (i32.const 1))) (i32.const 0))))
      (call $sha5)
      (local.set $t (i32.const 0))
      (loop $targets
        (if (call $matches (local.get $t))
          (then
            (call $copy (i32.add (i32.const 1400) (i32.shl (local.get $t) (i32.const 3))) (i32.const 1440) (i32.const 5))
            (i32.store8 (i32.add (i32.const 1405) (i32.shl (local.get $t) (i32.const 3))) (i32.const 1))))
        (local.set $t (i32.add (local.get $t) (i32.const 1)))
        (br_if $targets (i32.lt_u (local.get $t) (i32.const 3))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $all (i32.lt_u (local.get $n) (i32.const 11881376))))
    ;; print in the task order: password => hash
    (local.set $t (i32.const 0))
    (loop $print
      (if (i32.load8_u (i32.add (i32.const 1405) (i32.shl (local.get $t) (i32.const 3))))
        (then
          (local.set $i (i32.const 0))
          (loop $pw
            (call $putc (i32.load8_u (i32.add (i32.add (i32.const 1400) (i32.shl (local.get $t) (i32.const 3))) (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br_if $pw (i32.lt_u (local.get $i) (i32.const 5))))
          (local.set $i (i32.const 0))
          (loop $arrow
            (call $putc (i32.load8_u (i32.add (i32.const 3000) (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br_if $arrow (i32.lt_u (local.get $i) (i32.const 4))))
          (local.set $i (i32.const 0))
          (loop $hash
            (call $putc (i32.load8_u (i32.add (i32.add (i32.const 1024) (i32.shl (local.get $t) (i32.const 6))) (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br_if $hash (i32.lt_u (local.get $i) (i32.const 64))))
          (call $putc (i32.const 10))))
      (local.set $t (i32.add (local.get $t) (i32.const 1)))
      (br_if $print (i32.lt_u (local.get $t) (i32.const 3))))
    (call $flush))
)
