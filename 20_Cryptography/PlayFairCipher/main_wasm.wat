;; Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. The task's example is fixed in data segments; J = I only.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   128      keyword "Playfair example" (16 bytes)
  ;;   256      plain text "Hide the gold in...the TREESTUMP!!!" (35 bytes)
  ;;   512      the 5x5 table, 25 letters row by row        544  used[26]
  ;;   640      clean text      1024  encoded text      1280  decoded text
  ;;   2048     "The table to be used is :\n\n" (27)   2112 "\nEncoded text is : " (19)
  ;;   2176     "Decoded text is : " (18)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $tbl i32 (i32.const 512))
  (global $used i32 (i32.const 544))
  (global $clean i32 (i32.const 640))
  (global $enc i32 (i32.const 1024))
  (global $dec i32 (i32.const 1280))

  (data (i32.const 128) "Playfair example")
  (data (i32.const 256) "Hide the gold in...the TREESTUMP!!!")
  (data (i32.const 2048) "The table to be used is :\n\n")
  (data (i32.const 2112) "\nEncoded text is : ")
  (data (i32.const 2176) "Decoded text is : ")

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the cipher ----
  (func $upper (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
      (then (i32.sub (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  (func $tbl_at (param $i i32) (result i32)
    (i32.load8_u (i32.add (global.get $tbl) (local.get $i))))

  ;; Fill the table: the keyword first, then the alphabet; J is left out (J = I).
  (func $build_table (param $kw i32) (param $kwlen i32)
    (local $k i32) (local $n i32) (local $c i32)
    (i32.store8 (i32.add (global.get $used) (i32.const 9)) (i32.const 1)) ;; J used
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $n) (i32.const 25)))
        (if (i32.lt_u (local.get $k) (local.get $kwlen))
          (then (local.set $c (call $upper (i32.load8_u (i32.add (local.get $kw) (local.get $k))))))
          (else (local.set $c (i32.add (i32.const 65) (i32.sub (local.get $k) (local.get $kwlen))))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then
            (if (i32.eqz (i32.load8_u (i32.add (global.get $used) (i32.sub (local.get $c) (i32.const 65)))))
              (then
                (i32.store8 (i32.add (global.get $tbl) (local.get $n)) (local.get $c))
                (i32.store8 (i32.add (global.get $used) (i32.sub (local.get $c) (i32.const 65))) (i32.const 1))
                (local.set $n (i32.add (local.get $n) (i32.const 1)))))))
        (br $next))))

  ;; Clean text into $clean: letters only, J -> I, X between doubled letters, padded to even length.
  ;; Returns its length.
  (func $clean_text (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $len i32) (local $c i32) (local $prev i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $c (call $upper (i32.load8_u (i32.add (local.get $p) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then
            (if (i32.eq (local.get $c) (i32.const 74)) (then (local.set $c (i32.const 73))))
            (if (i32.eq (local.get $c) (local.get $prev))
              (then
                (i32.store8 (i32.add (global.get $clean) (local.get $len)) (i32.const 88))
                (local.set $len (i32.add (local.get $len) (i32.const 1)))))
            (i32.store8 (i32.add (global.get $clean) (local.get $len)) (local.get $c))
            (local.set $len (i32.add (local.get $len) (i32.const 1)))
            (local.set $prev (local.get $c))))
        (br $next)))
    ;; Dangling letter at end: add X, or Z after an X.
    (if (i32.and (local.get $len) (i32.const 1))
      (then
        (i32.store8 (i32.add (global.get $clean) (local.get $len))
          (select (i32.const 88) (i32.const 90)
            (i32.ne (i32.load8_u (i32.add (global.get $clean) (i32.sub (local.get $len) (i32.const 1)))) (i32.const 88))))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))))
    (local.get $len))

  (func $find (param $c i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 25)))
        (if (i32.eq (call $tbl_at (local.get $i)) (local.get $c)) (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  ;; Encrypt (shift 1) or decrypt (shift 4, that is -1 mod 5) the digram a b, storing two letters at $dst.
  (func $pair (param $a i32) (param $b i32) (param $shift i32) (param $dst i32)
    (local $p1 i32) (local $p2 i32) (local $row1 i32) (local $col1 i32) (local $row2 i32) (local $col2 i32)
    (local $x i32) (local $y i32)
    (local.set $p1 (call $find (local.get $a)))
    (local.set $p2 (call $find (local.get $b)))
    (local.set $row1 (i32.div_u (local.get $p1) (i32.const 5)))
    (local.set $col1 (i32.rem_u (local.get $p1) (i32.const 5)))
    (local.set $row2 (i32.div_u (local.get $p2) (i32.const 5)))
    (local.set $col2 (i32.rem_u (local.get $p2) (i32.const 5)))
    (if (i32.eq (local.get $row1) (local.get $row2))
      (then
        (local.set $x (call $tbl_at (i32.add (i32.mul (local.get $row1) (i32.const 5))
          (i32.rem_u (i32.add (local.get $col1) (local.get $shift)) (i32.const 5)))))
        (local.set $y (call $tbl_at (i32.add (i32.mul (local.get $row2) (i32.const 5))
          (i32.rem_u (i32.add (local.get $col2) (local.get $shift)) (i32.const 5))))))
      (else
        (if (i32.eq (local.get $col1) (local.get $col2))
          (then
            (local.set $x (call $tbl_at (i32.add (i32.mul (i32.rem_u (i32.add (local.get $row1) (local.get $shift)) (i32.const 5)) (i32.const 5))
              (local.get $col1))))
            (local.set $y (call $tbl_at (i32.add (i32.mul (i32.rem_u (i32.add (local.get $row2) (local.get $shift)) (i32.const 5)) (i32.const 5))
              (local.get $col2)))))
          (else
            (local.set $x (call $tbl_at (i32.add (i32.mul (local.get $row1) (i32.const 5)) (local.get $col2))))
            (local.set $y (call $tbl_at (i32.add (i32.mul (local.get $row2) (i32.const 5)) (local.get $col1))))))))
    (i32.store8 (local.get $dst) (local.get $x))
    (i32.store8 (i32.add (local.get $dst) (i32.const 1)) (local.get $y)))

  ;; Encode the clean text into $enc as digrams separated by spaces; returns the length.
  (func $encode (param $l i32) (result i32) (local $i i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l)))
        (call $pair
          (i32.load8_u (i32.add (global.get $clean) (local.get $i)))
          (i32.load8_u (i32.add (global.get $clean) (i32.add (local.get $i) (i32.const 1))))
          (i32.const 1) (i32.add (global.get $enc) (local.get $n)))
        (local.set $n (i32.add (local.get $n) (i32.const 2)))
        (if (i32.lt_u (i32.add (local.get $i) (i32.const 2)) (local.get $l))
          (then
            (i32.store8 (i32.add (global.get $enc) (local.get $n)) (i32.const 32))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 2)))
        (br $next)))
    (local.get $n))

  ;; Decode $enc (length $l, with spaces) into $dec the same way.
  (func $decode (param $l i32) (result i32) (local $i i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l)))
        (call $pair
          (i32.load8_u (i32.add (global.get $enc) (local.get $i)))
          (i32.load8_u (i32.add (global.get $enc) (i32.add (local.get $i) (i32.const 1))))
          (i32.const 4) (i32.add (global.get $dec) (local.get $n)))
        (local.set $n (i32.add (local.get $n) (i32.const 2)))
        (if (i32.lt_u (i32.add (local.get $i) (i32.const 3)) (local.get $l))
          (then
            (i32.store8 (i32.add (global.get $dec) (local.get $n)) (i32.const 32))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 3)))
        (br $next)))
    (local.get $n))

  (func $print_table (local $i i32) (local $j i32)
    (call $put_mem (i32.const 2048) (i32.const 27))
    (block $rows_done
      (loop $rows
        (br_if $rows_done (i32.ge_u (local.get $i) (i32.const 5)))
        (local.set $j (i32.const 0))
        (block $cols_done
          (loop $cols
            (br_if $cols_done (i32.ge_u (local.get $j) (i32.const 5)))
            (if (i32.gt_u (local.get $j) (i32.const 0)) (then (call $putc (i32.const 32))))
            (call $putc (call $tbl_at (i32.add (i32.mul (local.get $i) (i32.const 5)) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cols)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rows))))

  (func (export "_start") (local $n i32) (local $m i32)
    (call $build_table (i32.const 128) (i32.const 16))
    (call $print_table)
    (local.set $n (call $encode (call $clean_text (i32.const 256) (i32.const 35))))
    (call $put_mem (i32.const 2112) (i32.const 19))
    (call $put_mem (global.get $enc) (local.get $n))
    (call $putc (i32.const 10))
    (local.set $m (call $decode (local.get $n)))
    (call $put_mem (i32.const 2176) (i32.const 18))
    (call $put_mem (global.get $dec) (local.get $m))
    (call $putc (i32.const 10))
    (call $flush)))
