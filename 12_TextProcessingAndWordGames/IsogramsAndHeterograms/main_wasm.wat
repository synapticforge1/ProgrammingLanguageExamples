;; Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run --dir . main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 8)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result   12..15 fd from path_open
  ;;   16..63   scratch for int->text   1024..1535  128 i32 character counters
  ;;   2048..   string constants        8192..16383  output buffer (flushed once at the end)
  ;;   16384..  result entries, 12 bytes each: word pointer, word length, n
  ;;   65536..  contents of rsc/unixdict.txt (read through the WASI preopened directory fd 3)
  (global $out (mut i32) (i32.const 8192))
  (data (i32.const 2048) "rsc/unixdict.txt")
  (data (i32.const 2064) "Error: Could not find the file at rsc/unixdict.txt\0a")
  (data (i32.const 2128) "-isograms: ")
  (data (i32.const 2144) ") heterograms with more than 10 chars:\0a")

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

  ;; lower-case ASCII letter
  (func $lower (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
      (then (i32.add (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  ;; address of the counter for a character
  (func $ctr (param $c i32) (result i32)
    (i32.add (i32.const 1024) (i32.shl (i32.and (call $lower (local.get $c)) (i32.const 127)) (i32.const 2))))

  ;; n when every character of the word is used exactly n times, else 0
  (func $level (param $p i32) (param $len i32) (result i32)
    (local $i i32) (local $n i32) (local $ok i32) (local $a i32)
    (if (i32.eqz (local.get $len)) (then (return (i32.const 0))))
    (local.set $i (i32.const 0))
    (loop $count
      (local.set $a (call $ctr (i32.load8_u (i32.add (local.get $p) (local.get $i)))))
      (i32.store (local.get $a) (i32.add (i32.load (local.get $a)) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $count (i32.lt_u (local.get $i) (local.get $len))))
    (local.set $n (i32.load (call $ctr (i32.load8_u (local.get $p)))))
    (local.set $ok (i32.const 1))
    (local.set $i (i32.const 0))
    (loop $check
      (local.set $a (call $ctr (i32.load8_u (i32.add (local.get $p) (local.get $i)))))
      (if (i32.ne (i32.load (local.get $a)) (local.get $n)) (then (local.set $ok (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $check (i32.lt_u (local.get $i) (local.get $len))))
    ;; reset the counters for the next word
    (local.set $i (i32.const 0))
    (loop $reset
      (i32.store (call $ctr (i32.load8_u (i32.add (local.get $p) (local.get $i)))) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $reset (i32.lt_u (local.get $i) (local.get $len))))
    (if (result i32) (local.get $ok) (then (local.get $n)) (else (i32.const 0))))

  ;; 1 when entry A sorts strictly before entry B: larger n, then longer word, then alphabetical
  (func $before (param $p1 i32) (param $l1 i32) (param $n1 i32) (param $p2 i32) (param $l2 i32) (param $n2 i32)
    (result i32) (local $i i32) (local $a i32) (local $b i32)
    (if (i32.ne (local.get $n1) (local.get $n2)) (then (return (i32.gt_u (local.get $n1) (local.get $n2)))))
    (if (i32.ne (local.get $l1) (local.get $l2)) (then (return (i32.gt_u (local.get $l1) (local.get $l2)))))
    (loop $cmp
      (if (i32.lt_u (local.get $i) (local.get $l1))
        (then
          (local.set $a (i32.load8_u (i32.add (local.get $p1) (local.get $i))))
          (local.set $b (i32.load8_u (i32.add (local.get $p2) (local.get $i))))
          (if (i32.ne (local.get $a) (local.get $b)) (then (return (i32.lt_u (local.get $a) (local.get $b)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $cmp))))
    (i32.const 0))

  ;; address of result entry i
  (func $ent (param $i i32) (result i32)
    (i32.add (i32.const 16384) (i32.mul (local.get $i) (i32.const 12))))

  ;; print entries i..j-1 as ['a', 'b'] followed by a newline
  (func $put_list (param $i i32) (param $j i32) (local $k i32)
    (call $putc (i32.const 91)) ;; '['
    (local.set $k (local.get $i))
    (loop $next
      (if (i32.gt_u (local.get $k) (local.get $i))
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
      (call $putc (i32.const 39))
      (call $put_str (i32.load (call $ent (local.get $k))) (i32.load offset=4 (call $ent (local.get $k))))
      (call $putc (i32.const 39))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $k) (local.get $j))))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  (func (export "_start")
    (local $size i32) (local $pos i32) (local $start i32) (local $len i32) (local $n i32)
    (local $cnt i32) (local $i i32) (local $j i32) (local $e i32)
    (local $tp i32) (local $tl i32) (local $tn i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then
        (call $put_str (i32.const 2064) (i32.const 51))
        (call $flush)
        (return)))
    (local.set $size (i32.add (local.get $size) (i32.const 65536)))   ;; end address
    (local.set $pos (i32.const 65536))
    ;; collect the n-isograms with n > 1 and the heterograms longer than 10 characters
    (block $done
      (loop $next
        (block $skipped
          (loop $skip
            (br_if $skipped (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $skipped (i32.gt_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $skip)))
        (br_if $done (i32.ge_u (local.get $pos) (local.get $size)))
        (local.set $start (local.get $pos))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $scanned (i32.le_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $scan)))
        (local.set $len (i32.sub (local.get $pos) (local.get $start)))
        (local.set $n (call $level (local.get $start) (local.get $len)))
        (if (i32.or (i32.gt_u (local.get $n) (i32.const 1))
                    (i32.and (i32.eq (local.get $n) (i32.const 1)) (i32.gt_u (local.get $len) (i32.const 10))))
          (then
            (local.set $e (call $ent (local.get $cnt)))
            (i32.store (local.get $e) (local.get $start))
            (i32.store offset=4 (local.get $e) (local.get $len))
            (i32.store offset=8 (local.get $e) (local.get $n))
            (local.set $cnt (i32.add (local.get $cnt) (i32.const 1)))))
        (br $next)))
    ;; insertion sort: larger n first, then longer word, then alphabetical
    (local.set $i (i32.const 1))
    (block $sorted
      (loop $outer
        (br_if $sorted (i32.ge_u (local.get $i) (local.get $cnt)))
        (local.set $e (call $ent (local.get $i)))
        (local.set $tp (i32.load (local.get $e)))
        (local.set $tl (i32.load offset=4 (local.get $e)))
        (local.set $tn (i32.load offset=8 (local.get $e)))
        (local.set $j (local.get $i))
        (block $placed
          (loop $shift
            (br_if $placed (i32.eqz (local.get $j)))
            (local.set $e (call $ent (i32.sub (local.get $j) (i32.const 1))))
            (br_if $placed (i32.eqz (call $before (local.get $tp) (local.get $tl) (local.get $tn)
                                                  (i32.load (local.get $e)) (i32.load offset=4 (local.get $e))
                                                  (i32.load offset=8 (local.get $e)))))
            (i64.store (call $ent (local.get $j)) (i64.load (local.get $e)))
            (i32.store offset=8 (call $ent (local.get $j)) (i32.load offset=8 (local.get $e)))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $shift)))
        (local.set $e (call $ent (local.get $j)))
        (i32.store (local.get $e) (local.get $tp))
        (i32.store offset=4 (local.get $e) (local.get $tl))
        (i32.store offset=8 (local.get $e) (local.get $tn))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    ;; one line per n, from the largest n down
    (local.set $i (i32.const 0))
    (block $groups
      (loop $group
        (br_if $groups (i32.ge_u (local.get $i) (local.get $cnt)))
        (local.set $n (i32.load offset=8 (call $ent (local.get $i))))
        (br_if $groups (i32.le_u (local.get $n) (i32.const 1)))
        (local.set $j (local.get $i))
        (block $end
          (loop $find
            (br_if $end (i32.ge_u (local.get $j) (local.get $cnt)))
            (br_if $end (i32.ne (i32.load offset=8 (call $ent (local.get $j))) (local.get $n)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $find)))
        (call $putc (i32.const 40)) ;; '('
        (call $put_int (i32.sub (local.get $j) (local.get $i)))
        (call $putc (i32.const 41)) ;; ')'
        (call $putc (i32.const 32))
        (call $put_int (local.get $n))
        (call $put_str (i32.const 2128) (i32.const 11))
        (call $put_list (local.get $i) (local.get $j))
        (local.set $i (local.get $j))
        (br $group)))
    ;; the heterograms are what is left
    (call $putc (i32.const 10))
    (call $putc (i32.const 40))
    (call $put_int (i32.sub (local.get $cnt) (local.get $i)))
    (call $put_str (i32.const 2144) (i32.const 39))
    (call $put_list (local.get $i) (local.get $cnt))
    (call $flush)))
