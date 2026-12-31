;; Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/tasklist_sorenson.txt from the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
;; Tokens are (address, length) slices of a lowercased copy of the file (bigrams are two UTF-8 code points; ASCII
;; lowercasing). The multiset intersection marks each matched token of the task as used. Values are kept as the
;; ratio 2*|A n B| / (|A| + |B|), compared by cross-multiplication, and printed with six decimals from integers.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "rsc/tasklist_sorenson.txt" (25)
  ;;   512 "Primordial primes" (17)  544 "Sunkist-Giuliani formula" (24)  576 "Sieve of Euripides" (18)
  ;;   608 "Chowder numbers" (15)    640 table of (address, length) pairs for those four   700 ":\n"
  ;;   4096..16383 output buffer
  ;;   16384..32767 line index: (start, length) pairs, 8 bytes each
  ;;   32768..34815 picked flags   34816..36863 test tokens   36864..40959 task tokens   40960..41215 used flags
  ;;   42000..50191 numerators (2*|A n B|)   50192..58383 denominators (|A| + |B|)   58400.. lowercase test phrase
  ;;   65536..  the file text (36712 bytes)   131072..  its lowercase copy
  (memory (export "memory") 4)
  (data (i32.const 256) "rsc/tasklist_sorenson.txt")
  (data (i32.const 512) "Primordial primes")
  (data (i32.const 544) "Sunkist-Giuliani formula")
  (data (i32.const 576) "Sieve of Euripides")
  (data (i32.const 608) "Chowder numbers")
  (data (i32.const 640) "\00\02\00\00\11\00\00\00\20\02\00\00\18\00\00\00\40\02\00\00\12\00\00\00\60\02\00\00\0f\00\00\00")
  (data (i32.const 700) ":\0a")
  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $put_int (param $n i64)
    (if (i64.ge_u (local.get $n) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $n) (i64.const 10)))))
    (call $putc (i32.wrap_i64 (i64.add (i64.const 48) (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; num/den with six decimals, rounded half up
  (func $put_fixed6 (param $num i32) (param $den i32)
    (local $q i64) (local $frac i64) (local $div i64)
    (local.set $q (i64.div_u
      (i64.add (i64.mul (i64.extend_i32_u (local.get $num)) (i64.const 2000000)) (i64.extend_i32_u (local.get $den)))
      (i64.mul (i64.const 2) (i64.extend_i32_u (local.get $den)))))
    (call $put_int (i64.div_u (local.get $q) (i64.const 1000000)))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 1000000)))
    (local.set $div (i64.const 100000))
    (loop $digits
      (call $putc (i32.wrap_i64 (i64.add (i64.const 48)
        (i64.rem_u (i64.div_u (local.get $frac) (local.get $div)) (i64.const 10)))))
      (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
      (br_if $digits (i64.gt_u (local.get $div) (i64.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; copy src to dst with ASCII capitals lowercased
  (func $lower_copy (param $src i32) (param $dst i32) (param $len i32)
    (local $i i32) (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then (local.set $c (i32.add (local.get $c) (i32.const 32)))))
        (i32.store8 (i32.add (local.get $dst) (local.get $i)) (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; convert a phrase into bigram tokens of its words: stores (address, length) pairs at $tok, returns the count
  (func $tokenize (param $txt i32) (param $len i32) (param $tok i32) (result i32)
    (local $i i32) (local $ws i32) (local $we i32) (local $pos i32) (local $prev i32)
    (local $cnt i32) (local $step i32) (local $n i32) (local $c i32)
    (local.set $i (local.get $txt))
    (local.set $we (i32.add (local.get $txt) (local.get $len)))
    (block $done
      (loop $words
        ;; skip spaces
        (block $skipped
          (loop $skip
            (br_if $skipped (i32.ge_u (local.get $i) (local.get $we)))
            (br_if $skipped (i32.ne (i32.load8_u (local.get $i)) (i32.const 32)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $skip)))
        (br_if $done (i32.ge_u (local.get $i) (local.get $we)))
        (local.set $ws (local.get $i))
        (block $ended
          (loop $scan
            (br_if $ended (i32.ge_u (local.get $i) (local.get $we)))
            (br_if $ended (i32.eq (i32.load8_u (local.get $i)) (i32.const 32)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $scan)))
        ;; the word is [ws, i): walk its code points
        (local.set $pos (local.get $ws))
        (local.set $prev (local.get $ws))
        (local.set $cnt (i32.const 0))
        (block $walked
          (loop $walk
            (br_if $walked (i32.ge_u (local.get $pos) (local.get $i)))
            (local.set $c (i32.load8_u (local.get $pos)))
            (local.set $step (i32.const 1))
            (if (i32.ge_u (local.get $c) (i32.const 192)) (then (local.set $step (i32.const 2))))
            (if (i32.ge_u (local.get $c) (i32.const 224)) (then (local.set $step (i32.const 3))))
            (if (i32.ge_u (local.get $c) (i32.const 240)) (then (local.set $step (i32.const 4))))
            (if (i32.ge_u (local.get $cnt) (i32.const 1))
              (then
                (i32.store (i32.add (local.get $tok) (i32.shl (local.get $n) (i32.const 3))) (local.get $prev))
                (i32.store (i32.add (local.get $tok) (i32.add (i32.shl (local.get $n) (i32.const 3)) (i32.const 4)))
                  (i32.sub (i32.add (local.get $pos) (local.get $step)) (local.get $prev)))
                (local.set $n (i32.add (local.get $n) (i32.const 1)))))
            (local.set $prev (local.get $pos))
            (local.set $pos (i32.add (local.get $pos) (local.get $step)))
            (local.set $cnt (i32.add (local.get $cnt) (i32.const 1)))
            (br $walk)))
        (if (i32.eq (local.get $cnt) (i32.const 1))
          (then
            (i32.store (i32.add (local.get $tok) (i32.shl (local.get $n) (i32.const 3))) (local.get $ws))
            (i32.store (i32.add (local.get $tok) (i32.add (i32.shl (local.get $n) (i32.const 3)) (i32.const 4)))
              (i32.sub (local.get $i) (local.get $ws)))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (br $words)))
    (local.get $n))

  ;; 1 when the byte strings are equal
  (func $bytes_eq (param $p1 i32) (param $l1 i32) (param $p2 i32) (param $l2 i32) (result i32)
    (local $i i32)
    (if (i32.ne (local.get $l1) (local.get $l2)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l1)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $p1) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $p2) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; 1 when byte string 1 sorts after byte string 2 (byte order)
  (func $bytes_after (param $p1 i32) (param $l1 i32) (param $p2 i32) (param $l2 i32) (result i32)
    (local $i i32) (local $n i32) (local $a i32) (local $b i32)
    (local.set $n (select (local.get $l1) (local.get $l2) (i32.lt_u (local.get $l1) (local.get $l2))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $a (i32.load8_u (i32.add (local.get $p1) (local.get $i))))
        (local.set $b (i32.load8_u (i32.add (local.get $p2) (local.get $i))))
        (if (i32.ne (local.get $a) (local.get $b))
          (then (return (i32.gt_u (local.get $a) (local.get $b)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.gt_u (local.get $l1) (local.get $l2)))

  ;; |A n B| of two token lists (multiset intersection)
  (func $inter (param $ta i32) (param $na i32) (param $tb i32) (param $nb i32) (result i32)
    (local $i i32) (local $j i32) (local $inter i32)
    (memory.fill (i32.const 40960) (i32.const 0) (i32.const 256))
    (loop $outer
      (if (i32.lt_u (local.get $i) (local.get $na))
        (then
          (local.set $j (i32.const 0))
          (block $found
            (loop $inner
              (br_if $found (i32.ge_u (local.get $j) (local.get $nb)))
              (if (i32.and
                    (i32.eqz (i32.load8_u (i32.add (i32.const 40960) (local.get $j))))
                    (call $bytes_eq
                      (i32.load (i32.add (local.get $ta) (i32.shl (local.get $i) (i32.const 3))))
                      (i32.load (i32.add (local.get $ta) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4))))
                      (i32.load (i32.add (local.get $tb) (i32.shl (local.get $j) (i32.const 3))))
                      (i32.load (i32.add (local.get $tb) (i32.add (i32.shl (local.get $j) (i32.const 3)) (i32.const 4))))))
                (then
                  (i32.store8 (i32.add (i32.const 40960) (local.get $j)) (i32.const 1))
                  (local.set $inter (i32.add (local.get $inter) (i32.const 1)))
                  (br $found)))
              (local.set $j (i32.add (local.get $j) (i32.const 1)))
              (br $inner)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $outer))))
    (local.get $inter))

  ;; is line $i ranked before line $b: value descending, ties by task text descending
  (func $before (param $i i32) (param $b i32) (result i32)
    (local $l i32) (local $r i32)
    (local.set $l (i32.mul (i32.load (i32.add (i32.const 42000) (i32.shl (local.get $i) (i32.const 2))))
                           (i32.load (i32.add (i32.const 50192) (i32.shl (local.get $b) (i32.const 2))))))
    (local.set $r (i32.mul (i32.load (i32.add (i32.const 42000) (i32.shl (local.get $b) (i32.const 2))))
                           (i32.load (i32.add (i32.const 50192) (i32.shl (local.get $i) (i32.const 2))))))
    (if (i32.ne (local.get $l) (local.get $r))
      (then (return (i32.gt_u (local.get $l) (local.get $r)))))
    (call $bytes_after
      (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $i) (i32.const 3))))
      (i32.load (i32.add (i32.const 16388) (i32.shl (local.get $i) (i32.const 3))))
      (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $b) (i32.const 3))))
      (i32.load (i32.add (i32.const 16388) (i32.shl (local.get $b) (i32.const 3))))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $s i32) (local $count i32)
    (local $t i32) (local $tp i32) (local $tl i32) (local $nt i32) (local $k i32) (local $nk i32)
    (local $r i32) (local $best i32) (local $ls i32) (local $ll i32)
    ;; read rsc/tasklist_sorenson.txt through the preopened directory (fd 3)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 25) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (call $lower_copy (global.get $text) (i32.const 131072) (global.get $tlen))

    ;; split on "\n" into the line index
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (loop $lines
      (local.set $s (local.get $p))
      (block $eol
        (loop $find
          (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
          (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $find)))
      (i32.store (i32.add (i32.const 16384) (i32.shl (local.get $count) (i32.const 3))) (local.get $s))
      (i32.store (i32.add (i32.const 16388) (i32.shl (local.get $count) (i32.const 3))) (i32.sub (local.get $p) (local.get $s)))
      (local.set $count (i32.add (local.get $count) (i32.const 1)))
      (if (i32.lt_u (local.get $p) (local.get $end))
        (then (local.set $p (i32.add (local.get $p) (i32.const 1))) (br $lines))))

    (loop $tests
      (local.set $tp (i32.load (i32.add (i32.const 640) (i32.shl (local.get $t) (i32.const 3)))))
      (local.set $tl (i32.load (i32.add (i32.const 644) (i32.shl (local.get $t) (i32.const 3)))))
      (call $lower_copy (local.get $tp) (i32.const 58400) (local.get $tl))
      (local.set $nt (call $tokenize (i32.const 58400) (local.get $tl) (i32.const 34816)))
      (local.set $k (i32.const 0))
      (loop $score
        (local.set $ls (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $k) (i32.const 3)))))
        (local.set $ll (i32.load (i32.add (i32.const 16388) (i32.shl (local.get $k) (i32.const 3)))))
        ;; the lowercase copy sits 65536 bytes above the file text
        (local.set $nk (call $tokenize (i32.add (local.get $ls) (i32.const 65536)) (local.get $ll) (i32.const 36864)))
        (i32.store (i32.add (i32.const 42000) (i32.shl (local.get $k) (i32.const 2)))
          (i32.shl (call $inter (i32.const 34816) (local.get $nt) (i32.const 36864) (local.get $nk)) (i32.const 1)))
        (i32.store (i32.add (i32.const 50192) (i32.shl (local.get $k) (i32.const 2)))
          (i32.add (local.get $nt) (local.get $nk)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $score (i32.lt_u (local.get $k) (local.get $count))))
      (memory.fill (i32.const 32768) (i32.const 0) (i32.const 2048))
      (call $putc (i32.const 10))
      (call $put_str (local.get $tp) (local.get $tl))
      (call $put_str (i32.const 700) (i32.const 2))
      (local.set $r (i32.const 0))
      (loop $top
        (local.set $best (i32.const -1))
        (local.set $k (i32.const 0))
        (loop $scan
          (if (i32.eqz (i32.load8_u (i32.add (i32.const 32768) (local.get $k))))
            (then
              (if (i32.or (i32.lt_s (local.get $best) (i32.const 0))
                          (call $before (local.get $k) (local.get $best)))
                (then (local.set $best (local.get $k))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $scan (i32.lt_u (local.get $k) (local.get $count))))
        (i32.store8 (i32.add (i32.const 32768) (local.get $best)) (i32.const 1))
        (call $putc (i32.const 32))
        (call $putc (i32.const 32))
        (call $put_fixed6
          (i32.load (i32.add (i32.const 42000) (i32.shl (local.get $best) (i32.const 2))))
          (i32.load (i32.add (i32.const 50192) (i32.shl (local.get $best) (i32.const 2)))))
        (call $putc (i32.const 32))
        (call $putc (i32.const 32))
        (call $put_str
          (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $best) (i32.const 3))))
          (i32.load (i32.add (i32.const 16388) (i32.shl (local.get $best) (i32.const 3)))))
        (call $putc (i32.const 10))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br_if $top (i32.lt_u (local.get $r) (i32.const 5))))
      (call $flush)
      (local.set $t (i32.add (local.get $t) (i32.const 1)))
      (br_if $tests (i32.lt_u (local.get $t) (i32.const 4)))))
)
