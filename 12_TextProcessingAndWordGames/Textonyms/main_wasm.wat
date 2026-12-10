;; Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run --dir . main_wasm.wat
;; Words go into an open-addressing hash table keyed by their digit text; each group keeps its words in file order.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 32)
  ;; Memory layout:
  ;;   0..7 iovec  8..11 result  12..15 fd  16..63 int->text scratch  1024.. string constants
  ;;   3072.. digit key scratch   3584.. selected groups   8192.. output buffer
  ;;   0x10000 file (256 KB)  0x50000 key pool  0x90000 word ptr  0xB0000 word len  0xD0000 word next
  ;;   0xF0000 group key ptr  0x110000 key len  0x130000 count  0x150000 head  0x170000 tail  0x190000 hash table
  (global $out (mut i32) (i32.const 8192))
  (global $kp (mut i32) (i32.const 0x50000))
  (global $ngroups (mut i32) (i32.const 0))
  (global $total (mut i32) (i32.const 0))
  (global $valid (mut i32) (i32.const 0))
  (data (i32.const 1024) "rsc/unixdict.txt") ;; "rsc/unixdict.txt"
  (data (i32.const 1040) "Error: The file 'rsc/unixdict.txt' was not found.\0a") ;; "Error: The file 'rsc/unixdict.txt' was not found.\n"
  (data (i32.const 1090) "Read ") ;; "Read "
  (data (i32.const 1095) " words from 'rsc/unixdict.txt'\0a\0aThere are ") ;; " words from 'rsc/unixdict.txt'\n\nThere are "
  (data (i32.const 1137) " words in rsc/unixdict.txt which can be represented by the Textonyms mapping.\0aThey require ") ;; " words in rsc/unixdict.txt which can be represented by the Textonyms mapping.\nThey require "
  (data (i32.const 1228) " digit combinations to represent them.\0a") ;; " digit combinations to represent them.\n"
  (data (i32.const 1267) " digit combinations represent Textonyms.\0a\0aThe numbers mapping to the most words map to ") ;; " digit combinations represent Textonyms.\n\nThe numbers mapping to the most words map to "
  (data (i32.const 1354) " words each:\0a") ;; " words each:\n"
  (data (i32.const 1367) "  ") ;; "  "
  (data (i32.const 1369) " maps to: ") ;; " maps to: "
  (data (i32.const 1379) ", ") ;; ", "
  (data (i32.const 1381) "\0aType a number or a word to get the translation and textonyms: ") ;; "\nType a number or a word to get the translation and textonyms: "
  (data (i32.const 1444) "\0a") ;; "\n"
  (data (i32.const 1445) "Thank you\0a") ;; "Thank you\n"
  (data (i32.const 1455) "  Number ") ;; "  Number "
  (data (i32.const 1464) " has the following textonyms in the dictionary: ") ;; " has the following textonyms in the dictionary: "
  (data (i32.const 1512) " has no textonyms in the dictionary.\0a") ;; " has no textonyms in the dictionary.\n"
  (data (i32.const 1549) "  Word ") ;; "  Word "
  (data (i32.const 1556) " is") ;; " is"
  (data (i32.const 1559) "n't") ;; "n't"
  (data (i32.const 1562) " in the dictionary and is number ") ;; " in the dictionary and is number "
  (data (i32.const 1595) " with textonyms: ") ;; " with textonyms: "
  (data (i32.const 1612) "  I don't understand '") ;; "  I don't understand '"
  (data (i32.const 1634) "'\0a") ;; "'\n"
  (data (i32.const 1636) "269") ;; "269"
  (data (i32.const 1639) "paw") ;; "paw"
  (data (i32.const 1642) "home") ;; "home"
  (data (i32.const 1646) "12") ;; "12"
  (data (i32.const 1648) "9999999999") ;; "9999999999"

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; read whole file into memory at 0x10000; returns byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 1024) (i32.const 16)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 0x10000) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 0x40000))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; ---- keypad mapping ----
  (func $digit (param $c i32) (result i32)
    (if (i32.or (i32.lt_u (local.get $c) (i32.const 97)) (i32.gt_u (local.get $c) (i32.const 122)))
      (then (return (i32.const 0))))
    ;; letters a..o: three per key from 2; p..s -> 7; t..v -> 8; w..z -> 9
    (if (i32.lt_u (local.get $c) (i32.const 112))      ;; a..o
      (then (return (i32.add (i32.const 50) (i32.div_u (i32.sub (local.get $c) (i32.const 97)) (i32.const 3))))))
    (if (i32.lt_u (local.get $c) (i32.const 116)) (then (return (i32.const 55))))  ;; p q r s
    (if (i32.lt_u (local.get $c) (i32.const 119)) (then (return (i32.const 56))))  ;; t u v
    (i32.const 57))

  ;; digit text of word (ptr,len) written to dst; 1 when every character is a-z, else 0
  (func $mkkey (param $p i32) (param $len i32) (param $dst i32) (result i32) (local $i i32) (local $d i32)
    (if (i32.gt_u (local.get $len) (i32.const 60)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $d (call $digit (i32.load8_u (i32.add (local.get $p) (local.get $i)))))
        (if (i32.eqz (local.get $d)) (then (return (i32.const 0))))
        (i32.store8 (i32.add (local.get $dst) (local.get $i)) (local.get $d))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  (func $streq (param $a i32) (param $al i32) (param $b i32) (param $bl i32) (result i32) (local $i i32)
    (if (i32.ne (local.get $al) (local.get $bl)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $al)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; three-way compare of two byte strings: -1, 0 or 1
  (func $cmp (param $a i32) (param $al i32) (param $b i32) (param $bl i32) (result i32)
    (local $i i32) (local $x i32) (local $y i32)
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.ge_u (local.get $i) (local.get $al)) (i32.ge_u (local.get $i) (local.get $bl))))
        (local.set $x (i32.load8_u (i32.add (local.get $a) (local.get $i))))
        (local.set $y (i32.load8_u (i32.add (local.get $b) (local.get $i))))
        (if (i32.lt_u (local.get $x) (local.get $y)) (then (return (i32.const -1))))
        (if (i32.gt_u (local.get $x) (local.get $y)) (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.lt_u (local.get $al) (local.get $bl)) (then (return (i32.const -1))))
    (if (i32.gt_u (local.get $al) (local.get $bl)) (then (return (i32.const 1))))
    (i32.const 0))

  ;; ---- group table ----
  (func $hash (param $p i32) (param $len i32) (result i32) (local $h i32) (local $i i32)
    (local.set $h (i32.const 0x811c9dc5))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $h (i32.mul (i32.xor (local.get $h) (i32.load8_u (i32.add (local.get $p) (local.get $i))))
                               (i32.const 16777619)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.and (local.get $h) (i32.const 65535)))

  ;; group id of a digit key, or -1; with $create set a missing group is added
  (func $lookup (param $k i32) (param $klen i32) (param $create i32) (result i32)
    (local $h i32) (local $e i32) (local $g i32) (local $i i32)
    (local.set $h (call $hash (local.get $k) (local.get $klen)))
    (loop $probe
      (local.set $e (i32.load (i32.add (i32.const 0x190000) (i32.shl (local.get $h) (i32.const 2)))))
      (if (i32.eqz (local.get $e))
        (then
          (if (i32.eqz (local.get $create)) (then (return (i32.const -1))))
          (local.set $g (global.get $ngroups))
          (global.set $ngroups (i32.add (local.get $g) (i32.const 1)))
          (i32.store (i32.add (i32.const 0xF0000) (i32.shl (local.get $g) (i32.const 2))) (global.get $kp))
          (i32.store (i32.add (i32.const 0x110000) (i32.shl (local.get $g) (i32.const 2))) (local.get $klen))
          (i32.store (i32.add (i32.const 0x150000) (i32.shl (local.get $g) (i32.const 2))) (i32.const -1))
          (local.set $i (i32.const 0))
          (block $copied
            (loop $copy
              (br_if $copied (i32.ge_u (local.get $i) (local.get $klen)))
              (i32.store8 (i32.add (global.get $kp) (local.get $i))
                          (i32.load8_u (i32.add (local.get $k) (local.get $i))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $copy)))
          (global.set $kp (i32.add (global.get $kp) (local.get $klen)))
          (i32.store (i32.add (i32.const 0x190000) (i32.shl (local.get $h) (i32.const 2)))
                     (i32.add (local.get $g) (i32.const 1)))
          (return (local.get $g))))
      (local.set $g (i32.sub (local.get $e) (i32.const 1)))
      (if (call $streq (local.get $k) (local.get $klen)
                       (i32.load (i32.add (i32.const 0xF0000) (i32.shl (local.get $g) (i32.const 2))))
                       (i32.load (i32.add (i32.const 0x110000) (i32.shl (local.get $g) (i32.const 2)))))
        (then (return (local.get $g))))
      (local.set $h (i32.and (i32.add (local.get $h) (i32.const 1)) (i32.const 65535)))
      (br $probe))
    (i32.const -1))

  ;; append word index $w to group $g (keeps file order)
  (func $append (param $g i32) (param $w i32) (local $a i32)
    (i32.store (i32.add (i32.const 0xD0000) (i32.shl (local.get $w) (i32.const 2))) (i32.const -1))
    (local.set $a (i32.add (i32.const 0x150000) (i32.shl (local.get $g) (i32.const 2))))
    (if (i32.eq (i32.load (local.get $a)) (i32.const -1))
      (then (i32.store (local.get $a) (local.get $w)))
      (else (i32.store (i32.add (i32.const 0xD0000)
                          (i32.shl (i32.load (i32.add (i32.const 0x170000) (i32.shl (local.get $g) (i32.const 2)))) (i32.const 2)))
                       (local.get $w))))
    (i32.store (i32.add (i32.const 0x170000) (i32.shl (local.get $g) (i32.const 2))) (local.get $w))
    (local.set $a (i32.add (i32.const 0x130000) (i32.shl (local.get $g) (i32.const 2))))
    (i32.store (local.get $a) (i32.add (i32.load (local.get $a)) (i32.const 1))))

  (func $count (param $g i32) (result i32)
    (i32.load (i32.add (i32.const 0x130000) (i32.shl (local.get $g) (i32.const 2)))))
  (func $keyptr (param $g i32) (result i32)
    (i32.load (i32.add (i32.const 0xF0000) (i32.shl (local.get $g) (i32.const 2)))))
  (func $keylen (param $g i32) (result i32)
    (i32.load (i32.add (i32.const 0x110000) (i32.shl (local.get $g) (i32.const 2)))))
  (func $wptr (param $w i32) (result i32)
    (i32.load (i32.add (i32.const 0x90000) (i32.shl (local.get $w) (i32.const 2)))))
  (func $wlen (param $w i32) (result i32)
    (i32.load (i32.add (i32.const 0xB0000) (i32.shl (local.get $w) (i32.const 2)))))
  (func $wnext (param $w i32) (result i32)
    (i32.load (i32.add (i32.const 0xD0000) (i32.shl (local.get $w) (i32.const 2)))))

  ;; print the words of a group separated by ", "
  (func $put_group (param $g i32) (local $w i32)
    (local.set $w (i32.load (i32.add (i32.const 0x150000) (i32.shl (local.get $g) (i32.const 2)))))
    (block $done
      (loop $next
        (br_if $done (i32.lt_s (local.get $w) (i32.const 0)))
        (call $put_str (call $wptr (local.get $w)) (call $wlen (local.get $w)))
        (local.set $w (call $wnext (local.get $w)))
        (if (i32.ge_s (local.get $w) (i32.const 0)) (then (call $put_str (i32.const 1379) (i32.const 2))))
        (br $next))))

  ;; 1 when the group holds the word (ptr,len)
  (func $has_word (param $g i32) (param $p i32) (param $len i32) (result i32) (local $w i32)
    (local.set $w (i32.load (i32.add (i32.const 0x150000) (i32.shl (local.get $g) (i32.const 2)))))
    (block $done
      (loop $next
        (br_if $done (i32.lt_s (local.get $w) (i32.const 0)))
        (if (call $streq (call $wptr (local.get $w)) (call $wlen (local.get $w)) (local.get $p) (local.get $len))
          (then (return (i32.const 1))))
        (local.set $w (call $wnext (local.get $w)))
        (br $next)))
    (i32.const 0))

  ;; read the word list, lower-case it in place and fill the group table
  (func $load (result i32)
    (local $size i32) (local $pos i32) (local $end i32) (local $start i32) (local $len i32)
    (local $i i32) (local $c i32) (local $w i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0)) (then (return (i32.const 0))))
    (local.set $pos (i32.const 0x10000))
    (local.set $end (i32.add (i32.const 0x10000) (local.get $size)))
    (block $done
      (loop $next
        (block $skipped
          (loop $skip
            (br_if $skipped (i32.ge_u (local.get $pos) (local.get $end)))
            (br_if $skipped (i32.gt_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $skip)))
        (br_if $done (i32.ge_u (local.get $pos) (local.get $end)))
        (local.set $start (local.get $pos))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $pos) (local.get $end)))
            (br_if $scanned (i32.le_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $c (i32.load8_u (local.get $pos)))
            (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
              (then (i32.store8 (local.get $pos) (i32.add (local.get $c) (i32.const 32)))))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $scan)))
        (local.set $len (i32.sub (local.get $pos) (local.get $start)))
        (local.set $w (global.get $total))
        (global.set $total (i32.add (local.get $w) (i32.const 1)))
        (i32.store (i32.add (i32.const 0x90000) (i32.shl (local.get $w) (i32.const 2))) (local.get $start))
        (i32.store (i32.add (i32.const 0xB0000) (i32.shl (local.get $w) (i32.const 2))) (local.get $len))
        (if (call $mkkey (local.get $start) (local.get $len) (i32.const 3072))
          (then
            (global.set $valid (i32.add (global.get $valid) (i32.const 1)))
            (call $append (call $lookup (i32.const 3072) (local.get $len) (i32.const 1)) (local.get $w))))
        (br $next)))
    (i32.const 1))

  ;; one scripted move of the interactive part; returns 0 when the session ends
  (func $move (param $p i32) (param $len i32) (result i32) (local $i i32) (local $all i32) (local $g i32)
    (call $put_str (i32.const 1381) (i32.const 63))
    (call $put_str (local.get $p) (local.get $len))
    (call $put_str (i32.const 1444) (i32.const 1))
    (if (i32.eqz (local.get $len))
      (then (call $put_str (i32.const 1445) (i32.const 10)) (return (i32.const 0))))
    (local.set $all (i32.const 1))
    (loop $chk
      (if (i32.or (i32.lt_u (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 50))
                  (i32.gt_u (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 57)))
        (then (local.set $all (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $chk (i32.lt_u (local.get $i) (local.get $len))))
    (if (local.get $all)
      (then
        (local.set $g (call $lookup (local.get $p) (local.get $len) (i32.const 0)))
        (if (i32.lt_s (local.get $g) (i32.const 0))
          (then
            (call $put_str (i32.const 1455) (i32.const 9)) (call $put_str (local.get $p) (local.get $len)) (call $put_str (i32.const 1512) (i32.const 37)))
          (else
            (call $put_str (i32.const 1455) (i32.const 9)) (call $put_str (local.get $p) (local.get $len)) (call $put_str (i32.const 1464) (i32.const 48))
            (call $put_group (local.get $g)) (call $put_str (i32.const 1444) (i32.const 1))))
        (return (i32.const 1))))
    (if (call $mkkey (local.get $p) (local.get $len) (i32.const 3072))
      (then
        (local.set $g (call $lookup (i32.const 3072) (local.get $len) (i32.const 0)))
        (call $put_str (i32.const 1549) (i32.const 7)) (call $put_str (local.get $p) (local.get $len)) (call $put_str (i32.const 1556) (i32.const 3))
        (if (i32.eqz (i32.and (i32.ge_s (local.get $g) (i32.const 0))
                              (if (result i32) (i32.ge_s (local.get $g) (i32.const 0))
                                (then (call $has_word (local.get $g) (local.get $p) (local.get $len)))
                                (else (i32.const 0)))))
          (then (call $put_str (i32.const 1559) (i32.const 3))))
        (call $put_str (i32.const 1562) (i32.const 33)) (call $put_str (i32.const 3072) (local.get $len)) (call $put_str (i32.const 1595) (i32.const 17))
        (if (i32.ge_s (local.get $g) (i32.const 0)) (then (call $put_group (local.get $g))))
        (call $put_str (i32.const 1444) (i32.const 1)))
      (else
        (call $put_str (i32.const 1612) (i32.const 22)) (call $put_str (local.get $p) (local.get $len)) (call $put_str (i32.const 1634) (i32.const 2))))
    (i32.const 1))

  (func (export "_start")
    (local $g i32) (local $c i32) (local $combos i32) (local $tx i32) (local $most i32)
    (local $n i32) (local $j i32) (local $k i32) (local $t i32)
    (if (i32.eqz (call $load))
      (then (call $put_str (i32.const 1040) (i32.const 50)) (call $flush) (return)))
    (loop $stats
      (local.set $c (call $count (local.get $g)))
      (if (i32.gt_u (local.get $c) (i32.const 1)) (then (local.set $tx (i32.add (local.get $tx) (i32.const 1)))))
      (if (i32.gt_u (local.get $c) (local.get $most)) (then (local.set $most (local.get $c))))
      (local.set $g (i32.add (local.get $g) (i32.const 1)))
      (br_if $stats (i32.lt_u (local.get $g) (global.get $ngroups))))
    (call $put_str (i32.const 1090) (i32.const 5)) (call $put_int (global.get $total))
    (call $put_str (i32.const 1095) (i32.const 42)) (call $put_int (global.get $valid))
    (call $put_str (i32.const 1137) (i32.const 91)) (call $put_int (global.get $ngroups))
    (call $put_str (i32.const 1228) (i32.const 39)) (call $put_int (local.get $tx))
    (call $put_str (i32.const 1267) (i32.const 87)) (call $put_int (local.get $most))
    (call $put_str (i32.const 1354) (i32.const 13))
    ;; groups with the most words, in key order (insertion sort)
    (local.set $g (i32.const 0))
    (loop $pick
      (if (i32.eq (call $count (local.get $g)) (local.get $most))
        (then
          (local.set $j (local.get $n))
          (block $placed
            (loop $shift
              (br_if $placed (i32.eqz (local.get $j)))
              (local.set $t (i32.load (i32.add (i32.const 3584) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))
              (br_if $placed (i32.le_s (call $cmp (call $keyptr (local.get $t)) (call $keylen (local.get $t))
                                                  (call $keyptr (local.get $g)) (call $keylen (local.get $g)))
                                       (i32.const 0)))
              (i32.store (i32.add (i32.const 3584) (i32.shl (local.get $j) (i32.const 2))) (local.get $t))
              (local.set $j (i32.sub (local.get $j) (i32.const 1)))
              (br $shift)))
          (i32.store (i32.add (i32.const 3584) (i32.shl (local.get $j) (i32.const 2))) (local.get $g))
          (local.set $n (i32.add (local.get $n) (i32.const 1)))))
      (local.set $g (i32.add (local.get $g) (i32.const 1)))
      (br_if $pick (i32.lt_u (local.get $g) (global.get $ngroups))))
    (loop $show
      (local.set $g (i32.load (i32.add (i32.const 3584) (i32.shl (local.get $k) (i32.const 2)))))
      (call $put_str (i32.const 1367) (i32.const 2)) (call $put_str (call $keyptr (local.get $g)) (call $keylen (local.get $g)))
      (call $put_str (i32.const 1369) (i32.const 10)) (call $put_group (local.get $g)) (call $put_str (i32.const 1444) (i32.const 1))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $show (i32.lt_u (local.get $k) (local.get $n))))
    ;; interactive conversions: fixed moves instead of stdin, so the output is deterministic
    (drop (call $move (i32.const 1636) (i32.const 3)))
    (drop (call $move (i32.const 1639) (i32.const 3)))
    (drop (call $move (i32.const 1642) (i32.const 4)))
    (drop (call $move (i32.const 1646) (i32.const 2)))
    (drop (call $move (i32.const 1648) (i32.const 10)))
    (drop (call $move (i32.const 1024) (i32.const 0)))
    (call $flush)))
