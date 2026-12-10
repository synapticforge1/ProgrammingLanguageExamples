;; Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run --dir . main_wasm.wasm (wat2wasm first)
;; The message "Rosetta Code" is stored already cleaned to upper-case letters ("ROSETTACODE").
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 16)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 bytes-written/read   12..15 fd   16..63 scratch for int->text
  ;;   1024..1087 directions (8 pairs of i32: dc, dr)   2048.. string constants
  ;;   4096..4195 grid cells (one byte each, 32 = empty)
  ;;   4352..6911 solutions: 128 records of 5 i32 (word record pointer, c, r, cc, rr)
  ;;   8192..16383 output buffer (flushed once at the end)
  ;;   65536.. file contents   300000.. word records of 12 bytes (length byte, then up to 10 letters)
  (global $out (mut i32) (i32.const 8192))
  (global $state (mut i32) (i32.const 12345))   ;; shared LCG state (unsigned 32-bit)
  (global $nsol (mut i32) (i32.const 0))

  (data (i32.const 1024) "\01\00\00\00\00\00\00\00")           ;; dir 0: (1, 0)
  (data (i32.const 1032) "\00\00\00\00\01\00\00\00")           ;; dir 1: (0, 1)
  (data (i32.const 1040) "\01\00\00\00\01\00\00\00")           ;; dir 2: (1, 1)
  (data (i32.const 1048) "\01\00\00\00\ff\ff\ff\ff")           ;; dir 3: (1, -1)
  (data (i32.const 1056) "\ff\ff\ff\ff\00\00\00\00")           ;; dir 4: (-1, 0)
  (data (i32.const 1064) "\00\00\00\00\ff\ff\ff\ff")           ;; dir 5: (0, -1)
  (data (i32.const 1072) "\ff\ff\ff\ff\ff\ff\ff\ff")           ;; dir 6: (-1, -1)
  (data (i32.const 1080) "\ff\ff\ff\ff\01\00\00\00")           ;; dir 7: (-1, 1)
  (data (i32.const 2048) "rsc/unixdict.txt")                   ;; 16 bytes
  (data (i32.const 2064) "Error: could not read rsc/unixdict.txt\n")   ;; 39 bytes
  (data (i32.const 2112) "Attempts: ")                         ;; 10 bytes
  (data (i32.const 2128) "Number of words: ")                  ;; 17 bytes
  (data (i32.const 2160) "\n     0  1  2  3  4  5  6  7  8  9\n\n")   ;; 36 bytes
  (data (i32.const 2208) "ROSETTACODE")                        ;; 11 bytes
  (data (i32.const 2224) "No grid to display\n")               ;; 19 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; read whole file into memory at 65536; returns byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 16)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 65536) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 65536))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; ---- shared generator: next pseudo-random integer in 0..n-1 ----
  (func $rnd (param $n i32) (result i32)
    (global.set $state
      (i32.add (i32.mul (global.get $state) (i32.const 1664525)) (i32.const 1013904223)))
    (i32.rem_u (i32.shr_u (global.get $state) (i32.const 8)) (local.get $n)))

  ;; split the file into words of 3..10 letters a-z and store them as 12-byte records; returns the count
  (func $load_words (param $size i32) (result i32)
    (local $pos i32) (local $end i32) (local $start i32) (local $len i32) (local $ok i32)
    (local $i i32) (local $ch i32) (local $count i32) (local $rec i32)
    (local.set $pos (i32.const 65536))
    (local.set $end (i32.add (i32.const 65536) (local.get $size)))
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
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $scan)))
        (local.set $len (i32.sub (local.get $pos) (local.get $start)))
        (if (i32.and (i32.ge_u (local.get $len) (i32.const 3)) (i32.le_u (local.get $len) (i32.const 10)))
          (then
            (local.set $ok (i32.const 1))
            (local.set $i (i32.const 0))
            (block $checked
              (loop $chk
                (br_if $checked (i32.ge_u (local.get $i) (local.get $len)))
                (local.set $ch (i32.load8_u (i32.add (local.get $start) (local.get $i))))
                (if (i32.or (i32.lt_u (local.get $ch) (i32.const 97)) (i32.gt_u (local.get $ch) (i32.const 122)))
                  (then (local.set $ok (i32.const 0)) (br $checked)))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br $chk)))
            (if (local.get $ok)
              (then
                (local.set $rec (i32.add (i32.const 300000) (i32.mul (local.get $count) (i32.const 12))))
                (i32.store8 (local.get $rec) (local.get $len))
                (local.set $i (i32.const 0))
                (loop $copy
                  (i32.store8 (i32.add (i32.add (local.get $rec) (i32.const 1)) (local.get $i))
                    (i32.load8_u (i32.add (local.get $start) (local.get $i))))
                  (local.set $i (i32.add (local.get $i) (i32.const 1)))
                  (br_if $copy (i32.lt_u (local.get $i) (local.get $len))))
                (local.set $count (i32.add (local.get $count) (i32.const 1)))))))
        (br $next)))
    (local.get $count))

  ;; Fisher-Yates shuffle of the word records
  (func $shuffle (param $n i32)
    (local $i i32) (local $j i32) (local $a i32) (local $b i32) (local $t i32) (local $k i32)
    (local.set $i (i32.sub (local.get $n) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $i) (i32.const 0)))
        (local.set $j (call $rnd (i32.add (local.get $i) (i32.const 1))))
        (local.set $a (i32.add (i32.const 300000) (i32.mul (local.get $i) (i32.const 12))))
        (local.set $b (i32.add (i32.const 300000) (i32.mul (local.get $j) (i32.const 12))))
        (local.set $k (i32.const 0))
        (loop $swap
          (local.set $t (i32.load (i32.add (local.get $a) (local.get $k))))
          (i32.store (i32.add (local.get $a) (local.get $k)) (i32.load (i32.add (local.get $b) (local.get $k))))
          (i32.store (i32.add (local.get $b) (local.get $k)) (local.get $t))
          (local.set $k (i32.add (local.get $k) (i32.const 4)))
          (br_if $swap (i32.lt_u (local.get $k) (i32.const 12))))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $next))))

  ;; clear the grid and the solutions, then scatter the message letters; returns the message length
  (func $place_message (result i32)
    (local $i i32) (local $gap i32) (local $pos i32)
    (memory.fill (i32.const 4096) (i32.const 32) (i32.const 100))
    (global.set $nsol (i32.const 0))
    (local.set $gap (i32.div_u (i32.const 100) (i32.const 11)))
    (loop $next
      (local.set $pos
        (i32.add (i32.mul (local.get $i) (local.get $gap))
                 (call $rnd (i32.add (local.get $gap) (i32.const 1)))))
      (i32.store8 (i32.add (i32.const 4096) (local.get $pos))
        (i32.load8_u (i32.add (i32.const 2208) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 11))))
    (i32.const 11))

  ;; word is a record pointer (length byte, then letters); returns the number of letters placed
  (func $try_location (param $word i32) (param $dir i32) (param $pos i32) (result i32)
    (local $r i32) (local $c i32) (local $len i32) (local $dc i32) (local $dr i32)
    (local $rr i32) (local $cc i32) (local $i i32) (local $cell i32) (local $ch i32)
    (local $overlaps i32) (local $placed i32) (local $rec i32)
    (local.set $r (i32.div_u (local.get $pos) (i32.const 10)))
    (local.set $c (i32.rem_u (local.get $pos) (i32.const 10)))
    (local.set $len (i32.load8_u (local.get $word)))
    (local.set $dc (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $dir) (i32.const 3)))))
    (local.set $dr (i32.load (i32.add (i32.const 1028) (i32.shl (local.get $dir) (i32.const 3)))))
    ;; check bounds
    (if (i32.and (i32.eq (local.get $dc) (i32.const 1))
                 (i32.gt_s (i32.add (local.get $len) (local.get $c)) (i32.const 10)))
      (then (return (i32.const 0))))
    (if (i32.and (i32.eq (local.get $dc) (i32.const -1))
                 (i32.gt_s (i32.sub (local.get $len) (i32.const 1)) (local.get $c)))
      (then (return (i32.const 0))))
    (if (i32.and (i32.eq (local.get $dr) (i32.const 1))
                 (i32.gt_s (i32.add (local.get $len) (local.get $r)) (i32.const 10)))
      (then (return (i32.const 0))))
    (if (i32.and (i32.eq (local.get $dr) (i32.const -1))
                 (i32.gt_s (i32.sub (local.get $len) (i32.const 1)) (local.get $r)))
      (then (return (i32.const 0))))
    ;; check cells
    (local.set $rr (local.get $r))
    (local.set $cc (local.get $c))
    (loop $chk
      (local.set $cell (i32.load8_u (i32.add (i32.const 4096)
        (i32.add (i32.mul (local.get $rr) (i32.const 10)) (local.get $cc)))))
      (local.set $ch (i32.load8_u (i32.add (i32.add (local.get $word) (i32.const 1)) (local.get $i))))
      (if (i32.and (i32.ne (local.get $cell) (i32.const 32)) (i32.ne (local.get $cell) (local.get $ch)))
        (then (return (i32.const 0))))
      (local.set $cc (i32.add (local.get $cc) (local.get $dc)))
      (local.set $rr (i32.add (local.get $rr) (local.get $dr)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $chk (i32.lt_u (local.get $i) (local.get $len))))
    ;; place
    (local.set $rr (local.get $r))
    (local.set $cc (local.get $c))
    (local.set $i (i32.const 0))
    (loop $put
      (local.set $cell (i32.add (i32.const 4096)
        (i32.add (i32.mul (local.get $rr) (i32.const 10)) (local.get $cc))))
      (local.set $ch (i32.load8_u (i32.add (i32.add (local.get $word) (i32.const 1)) (local.get $i))))
      (if (i32.eq (i32.load8_u (local.get $cell)) (local.get $ch))
        (then (local.set $overlaps (i32.add (local.get $overlaps) (i32.const 1))))
        (else (i32.store8 (local.get $cell) (local.get $ch))))
      (if (i32.lt_u (local.get $i) (i32.sub (local.get $len) (i32.const 1)))
        (then
          (local.set $cc (i32.add (local.get $cc) (local.get $dc)))
          (local.set $rr (i32.add (local.get $rr) (local.get $dr)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $put (i32.lt_u (local.get $i) (local.get $len))))
    (local.set $placed (i32.sub (local.get $len) (local.get $overlaps)))
    (if (i32.and (i32.gt_s (local.get $placed) (i32.const 0)) (i32.lt_u (global.get $nsol) (i32.const 128)))
      (then
        (local.set $rec (i32.add (i32.const 4352) (i32.mul (global.get $nsol) (i32.const 20))))
        (i32.store (local.get $rec) (local.get $word))
        (i32.store offset=4 (local.get $rec) (local.get $c))
        (i32.store offset=8 (local.get $rec) (local.get $r))
        (i32.store offset=12 (local.get $rec) (local.get $cc))
        (i32.store offset=16 (local.get $rec) (local.get $rr))
        (global.set $nsol (i32.add (global.get $nsol) (i32.const 1)))))
    (local.get $placed))

  (func $try_place_word (param $word i32) (result i32)
    (local $rand_dir i32) (local $rand_pos i32) (local $d i32) (local $p i32) (local $placed i32)
    (local.set $rand_dir (call $rnd (i32.const 8)))
    (local.set $rand_pos (call $rnd (i32.const 100)))
    (loop $dloop
      (local.set $p (i32.const 0))
      (loop $ploop
        (local.set $placed
          (call $try_location (local.get $word)
            (i32.rem_u (i32.add (local.get $d) (local.get $rand_dir)) (i32.const 8))
            (i32.rem_u (i32.add (local.get $p) (local.get $rand_pos)) (i32.const 100))))
        (if (i32.gt_s (local.get $placed) (i32.const 0)) (then (return (local.get $placed))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br_if $ploop (i32.lt_u (local.get $p) (i32.const 100))))
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (br_if $dloop (i32.lt_u (local.get $d) (i32.const 8))))
    (i32.const 0))

  ;; "word padded to 10" then " (c,r)(cc,rr)" for solution i
  (func $put_sol (param $i i32)
    (local $rec i32) (local $word i32) (local $len i32) (local $k i32)
    (local.set $rec (i32.add (i32.const 4352) (i32.mul (local.get $i) (i32.const 20))))
    (local.set $word (i32.load (local.get $rec)))
    (local.set $len (i32.load8_u (local.get $word)))
    (call $put_str (i32.add (local.get $word) (i32.const 1)) (local.get $len))
    (local.set $k (local.get $len))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_u (local.get $k) (i32.const 10)))
        (call $putc (i32.const 32))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $pad)))
    (call $putc (i32.const 32))
    (call $putc (i32.const 40))
    (call $put_int (i32.load offset=4 (local.get $rec)))
    (call $putc (i32.const 44))
    (call $put_int (i32.load offset=8 (local.get $rec)))
    (call $putc (i32.const 41))
    (call $putc (i32.const 40))
    (call $put_int (i32.load offset=12 (local.get $rec)))
    (call $putc (i32.const 44))
    (call $put_int (i32.load offset=16 (local.get $rec)))
    (call $putc (i32.const 41)))

  (func (export "_start")
    (local $size i32) (local $nwords i32) (local $attempt i32) (local $found i32)
    (local $target i32) (local $filled i32) (local $k i32) (local $r i32) (local $c i32) (local $i i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then
        (call $put_str (i32.const 2064) (i32.const 39))
        (call $flush)
        (return)))
    (local.set $nwords (call $load_words (local.get $size)))
    (block $attempts_done
      (loop $attempts
        (br_if $attempts_done (i32.ge_u (local.get $attempt) (i32.const 100)))
        (local.set $attempt (i32.add (local.get $attempt) (i32.const 1)))
        (call $shuffle (local.get $nwords))
        (local.set $target (i32.sub (i32.const 100) (call $place_message)))
        (local.set $filled (i32.const 0))
        (local.set $k (i32.const 0))
        (block $words_done
          (loop $words
            (br_if $words_done (i32.ge_u (local.get $k) (local.get $nwords)))
            (local.set $filled
              (i32.add (local.get $filled)
                (call $try_place_word
                  (i32.add (i32.const 300000) (i32.mul (local.get $k) (i32.const 12))))))
            (if (i32.eq (local.get $filled) (local.get $target))
              (then
                (if (i32.ge_u (global.get $nsol) (i32.const 25))
                  (then (local.set $found (local.get $attempt))))
                (br $words_done)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $words)))
        (br_if $attempts_done (local.get $found))
        (br $attempts)))
    (if (i32.eqz (local.get $found))
      (then
        (call $put_str (i32.const 2224) (i32.const 19))
        (call $flush)
        (return)))
    (call $put_str (i32.const 2112) (i32.const 10))
    (call $put_int (local.get $found))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2128) (i32.const 17))
    (call $put_int (global.get $nsol))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2160) (i32.const 36))
    (loop $rows
      (call $put_int (local.get $r))
      (call $putc (i32.const 32)) (call $putc (i32.const 32)) (call $putc (i32.const 32))
      (local.set $c (i32.const 0))
      (loop $cols
        (call $putc (i32.const 32))
        (call $putc (i32.load8_u (i32.add (i32.const 4096)
          (i32.add (i32.mul (local.get $r) (i32.const 10)) (local.get $c)))))
        (call $putc (i32.const 32))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cols (i32.lt_u (local.get $c) (i32.const 10))))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $r) (i32.const 10))))
    (call $putc (i32.const 10))
    (loop $pairs
      (if (i32.lt_u (i32.add (local.get $i) (i32.const 1)) (global.get $nsol))
        (then
          (call $put_sol (local.get $i))
          (call $putc (i32.const 32)) (call $putc (i32.const 32)) (call $putc (i32.const 32))
          (call $put_sol (i32.add (local.get $i) (i32.const 1)))
          (call $putc (i32.const 10))
          (local.set $i (i32.add (local.get $i) (i32.const 2)))
          (br $pairs))))
    (if (i32.lt_u (local.get $i) (global.get $nsol))
      (then
        (call $put_sol (local.get $i))
        (call $putc (i32.const 10))))
    (call $flush)))
