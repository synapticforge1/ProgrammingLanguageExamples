;; Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
;; Transliterated from main_py.py.
;; Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
;; WebAssembly text format using WASI (fd_write, clock_time_get, proc_exit). Run: wasmtime run main_wasm.wat
;; The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort (dense
;; non-negative range) or a hand-written quicksort (median-of-3 Hoare partition + insertion sort).
;; The "builtin" column is that same quicksort, since WASM has no library sort. All four sizes
;; (1000 .. 1000000) of main_py.py are used.
;; Timings are written to stderr (fd 2) and the sorted/sum lines to stdout (fd 1), each from its own buffer.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit" (func $proc_exit (param i32)))

  (memory (export "memory") 200)
  ;; Memory layout:
  ;;   0..7 iovec  8..11 nwritten  16..63 int->text scratch  72..79 clock result
  ;;   512.. string lengths (i32 x15)   576.. sizes (i32 x4)   592.. result array addresses (i32 x4)
  ;;   608.. sum of each result (i64 x4)   640.. mismatch flags (i32 x4)   1024.. string slots (32 bytes each)
  ;;   2048.. radix count table (257 x i32)   4096.. timing buffer (stderr, flushed once at the end)
  ;;   32768.. result-line buffer (stdout, flushed once at the end)
  ;;   65536.. data array (1,000,000 x i32)   4100000.. scratch array for radix sort
  ;;   8200000.. the first algorithm's result for each size (1,111,000 x i32)
  (global $out (mut i32) (i32.const 4096))
  (global $out2 (mut i32) (i32.const 32768))
  (global $seed (mut i64) (i64.const 0))
  (global $data i32 (i32.const 65536))
  (global $tmp i32 (i32.const 4100000))
  (global $cnt i32 (i32.const 2048))

  ;; lengths of the 12 string slots
  (data (i32.const 512)
    "\09\00\00\00" "\04\00\00\00" "\09\00\00\00" "\06\00\00\00" "\0a\00\00\00" "\0d\00\00\00"
    "\0c\00\00\00" "\0a\00\00\00" "\0a\00\00\00" "\04\00\00\00" "\10\00\00\00" "\0c\00\00\00"
    "\0e\00\00\00" "\06\00\00\00" "\06\00\00\00")
  ;; sizes: 1000 10000 100000 1000000
  (data (i32.const 576) "\e8\03\00\00" "\10\27\00\00" "\a0\86\01\00" "\40\42\0f\00")
  ;; addresses of the stored results for the four sizes
  (data (i32.const 592) "\40\1f\7d\00" "\e0\2e\7d\00" "\20\cb\7d\00" "\a0\e5\83\00")
  ;; string slots, 32 bytes apart
  (data (i32.const 1024) "Algorithm")
  (data (i32.const 1056) "ones")
  (data (i32.const 1088) "ascending")
  (data (i32.const 1120) "random")
  (data (i32.const 1152) "descending")
  (data (i32.const 1184) "quick_builtin")
  (data (i32.const 1216) "RADIX_ENGINE")
  (data (i32.const 1248) "WAT_HYBRID")
  (data (i32.const 1280) "--- Data: ")
  (data (i32.const 1312) " ---")
  (data (i32.const 1344) "All sorts agree.")
  (data (i32.const 1376) "MISMATCH in ")
  (data (i32.const 1408) ": sorted, sum ")
  (data (i32.const 1440) ", min ")
  (data (i32.const 1472) ", max ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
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

  (func $put_i64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; a non-negative int right-aligned in a field $w characters wide
  (func $put_int_r (param $v i32) (param $w i32) (local $d i32) (local $t i32)
    (local.set $t (local.get $v))
    (loop $count
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
      (br_if $count (i32.ne (local.get $t) (i32.const 0))))
    (block $done
      (loop $sp
        (br_if $done (i32.ge_u (local.get $d) (local.get $w)))
        (call $putc (i32.const 32))
        (local.set $w (i32.sub (local.get $w) (i32.const 1)))
        (br $sp)))
    (call $put_int (local.get $v)))

  ;; exchange the timing buffer pointer and the stdout buffer pointer
  (func $swap (local $t i32)
    (local.set $t (global.get $out))
    (global.set $out (global.get $out2))
    (global.set $out2 (local.get $t)))

  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_slot (param $k i32)
    (call $put_str
      (i32.add (i32.const 1024) (i32.shl (local.get $k) (i32.const 5)))
      (i32.load (i32.add (i32.const 512) (i32.shl (local.get $k) (i32.const 2))))))

  ;; pad with spaces until the field that began at $start is $w characters wide
  (func $pad (param $start i32) (param $w i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (i32.sub (global.get $out) (local.get $start)) (local.get $w)))
        (call $putc (i32.const 32))
        (br $next))))

  ;; print nanoseconds as seconds with 4 decimals (rounded)
  (func $put_secs (param $ns i64) (local $t i32) (local $f i32)
    (local.set $t (i32.wrap_i64
      (i64.div_u (i64.add (local.get $ns) (i64.const 50000)) (i64.const 100000))))
    (call $put_int (i32.div_u (local.get $t) (i32.const 10000)))
    (call $putc (i32.const 46)) ;; '.'
    (local.set $f (i32.rem_u (local.get $t) (i32.const 10000)))
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $f) (i32.const 1000))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $f) (i32.const 100)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $f) (i32.const 10)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $f) (i32.const 10)))))

  ;; write the bytes base..end to file descriptor fd
  (func $flush (param $fd i32) (param $base i32) (param $end i32)
    (i32.store (i32.const 0) (local.get $base))
    (i32.store (i32.const 4) (i32.sub (local.get $end) (local.get $base)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; flush the timings (stderr, $out) and the result lines (stdout, $out2), then exit when $code is not 0
  (func $finish (param $code i32)
    (call $flush (i32.const 2) (i32.const 4096) (global.get $out))
    (call $flush (i32.const 1) (i32.const 32768) (global.get $out2))
    (if (local.get $code) (then (call $proc_exit (local.get $code)))))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 72)))
    (i64.load (i32.const 72)))

  ;; ---- array access ----
  (func $ld (param $b i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $b) (i32.shl (local.get $i) (i32.const 2)))))
  (func $st (param $b i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $b) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; ---- data generation (Park-Miller minstd: s = s * 48271 mod 2147483647, starting at 1; value = s mod (n+1)) ----
  (func $make_data (param $sc i32) (param $n i32) (local $i i32) (local $v i32)
    (global.set $seed (i64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.eq (local.get $sc) (i32.const 0))
          (then (local.set $v (i32.const 1)))
          (else
            (if (i32.eq (local.get $sc) (i32.const 1))
              (then (local.set $v (local.get $i)))
              (else
                (if (i32.eq (local.get $sc) (i32.const 2))
                  (then
                    (global.set $seed
                      (i64.rem_u (i64.mul (global.get $seed) (i64.const 48271)) (i64.const 2147483647)))
                    (local.set $v (i32.wrap_i64
                      (i64.rem_u (global.get $seed)
                                 (i64.extend_i32_u (i32.add (local.get $n) (i32.const 1)))))))
                  (else (local.set $v (i32.sub (local.get $n) (local.get $i)))))))))
        (call $st (global.get $data) (local.get $i) (local.get $v))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $sum (param $n i32) (result i64) (local $i i32) (local $s i64)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $s (i64.add (local.get $s)
          (i64.extend_i32_s (call $ld (global.get $data) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $s))

  ;; 1 when the data is sorted and its sum still equals $sum0
  (func $verify (param $n i32) (param $sum0 i64) (result i32) (local $i i32)
    (if (i64.ne (call $sum (local.get $n)) (local.get $sum0)) (then (return (i32.const 0))))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.lt_s (call $ld (global.get $data) (local.get $i))
                      (call $ld (global.get $data) (i32.sub (local.get $i) (i32.const 1))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; ---- the first algorithm's result for each size: save it, then compare the others with it ----
  (func $save_ref (param $si i32) (param $n i32) (local $r i32) (local $i i32)
    (local.set $r (i32.load (i32.add (i32.const 592) (i32.shl (local.get $si) (i32.const 2)))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (call $st (local.get $r) (local.get $i) (call $ld (global.get $data) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; 1 when data[0..n) equals the saved result for size index $si
  (func $same_ref (param $si i32) (param $n i32) (result i32) (local $r i32) (local $i i32)
    (local.set $r (i32.load (i32.add (i32.const 592) (i32.shl (local.get $si) (i32.const 2)))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.ne (call $ld (local.get $r) (local.get $i)) (call $ld (global.get $data) (local.get $i)))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; ---- quicksort (the "builtin" of this program) ----
  (func $isort (param $b i32) (param $lo i32) (param $hi i32)
    (local $i i32) (local $j i32) (local $key i32)
    (local.set $i (i32.add (local.get $lo) (i32.const 1)))
    (block $done
      (loop $outer
        (br_if $done (i32.gt_s (local.get $i) (local.get $hi)))
        (local.set $key (call $ld (local.get $b) (local.get $i)))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $ib
          (loop $il
            (br_if $ib (i32.lt_s (local.get $j) (local.get $lo)))
            (br_if $ib (i32.le_s (call $ld (local.get $b) (local.get $j)) (local.get $key)))
            (call $st (local.get $b) (i32.add (local.get $j) (i32.const 1))
              (call $ld (local.get $b) (local.get $j)))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $il)))
        (call $st (local.get $b) (i32.add (local.get $j) (i32.const 1)) (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  (func $qsort (param $b i32) (param $lo i32) (param $hi i32)
    (local $i i32) (local $j i32) (local $p i32) (local $x i32) (local $y i32) (local $z i32)
    (local $t i32)
    (loop $outer
      (if (i32.le_s (i32.sub (local.get $hi) (local.get $lo)) (i32.const 16))
        (then
          (call $isort (local.get $b) (local.get $lo) (local.get $hi))
          (return)))
      ;; pivot = median of first, middle, last
      (local.set $x (call $ld (local.get $b) (local.get $lo)))
      (local.set $y (call $ld (local.get $b)
        (i32.shr_s (i32.add (local.get $lo) (local.get $hi)) (i32.const 1))))
      (local.set $z (call $ld (local.get $b) (local.get $hi)))
      ;; p = max(min(x,y), min(max(x,y), z))
      (local.set $p (select (local.get $x) (local.get $y) (i32.lt_s (local.get $x) (local.get $y)))) ;; min(x,y)
      (local.set $t (select (local.get $x) (local.get $y) (i32.gt_s (local.get $x) (local.get $y)))) ;; max(x,y)
      (local.set $t (select (local.get $t) (local.get $z) (i32.lt_s (local.get $t) (local.get $z)))) ;; min(max,z)
      (local.set $p (select (local.get $p) (local.get $t) (i32.gt_s (local.get $p) (local.get $t))))
      (local.set $i (i32.sub (local.get $lo) (i32.const 1)))
      (local.set $j (i32.add (local.get $hi) (i32.const 1)))
      (block $pd
        (loop $pl
          (loop $inc
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br_if $inc (i32.lt_s (call $ld (local.get $b) (local.get $i)) (local.get $p))))
          (loop $dec
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br_if $dec (i32.gt_s (call $ld (local.get $b) (local.get $j)) (local.get $p))))
          (br_if $pd (i32.ge_s (local.get $i) (local.get $j)))
          (local.set $t (call $ld (local.get $b) (local.get $i)))
          (call $st (local.get $b) (local.get $i) (call $ld (local.get $b) (local.get $j)))
          (call $st (local.get $b) (local.get $j) (local.get $t))
          (br $pl)))
      ;; recurse into the smaller part, loop on the larger
      (if (i32.lt_s (i32.sub (local.get $j) (local.get $lo)) (i32.sub (local.get $hi) (local.get $j)))
        (then
          (call $qsort (local.get $b) (local.get $lo) (local.get $j))
          (local.set $lo (i32.add (local.get $j) (i32.const 1))))
        (else
          (call $qsort (local.get $b) (i32.add (local.get $j) (i32.const 1)) (local.get $hi))
          (local.set $hi (local.get $j))))
      (br $outer)))

  (func $builtin (param $n i32)
    (call $qsort (global.get $data) (i32.const 0) (i32.sub (local.get $n) (i32.const 1))))

  ;; ---- base-256 LSD radix sort of data[0..n) (values >= 0, maximum $mx) ----
  (func $radix (param $n i32) (param $mx i32)
    (local $src i32) (local $dst i32) (local $shift i32) (local $i i32) (local $k i32) (local $t i32)
    (local.set $src (global.get $data))
    (local.set $dst (global.get $tmp))
    (block $done
      (loop $pass
        (br_if $done (i32.eqz (i32.and
          (i32.lt_u (local.get $shift) (i32.const 32))
          (i32.gt_s (i32.shr_s (local.get $mx) (local.get $shift)) (i32.const 0)))))
        ;; clear counts
        (local.set $i (i32.const 0))
        (loop $clr
          (call $st (global.get $cnt) (local.get $i) (i32.const 0))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $clr (i32.lt_u (local.get $i) (i32.const 257))))
        ;; count digit occurrences (stored one slot up)
        (local.set $i (i32.const 0))
        (loop $cl
          (local.set $k (i32.add (i32.const 1) (i32.and (i32.const 255)
            (i32.shr_s (call $ld (local.get $src) (local.get $i)) (local.get $shift)))))
          (call $st (global.get $cnt) (local.get $k)
            (i32.add (call $ld (global.get $cnt) (local.get $k)) (i32.const 1)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $cl (i32.lt_s (local.get $i) (local.get $n))))
        ;; prefix sums -> start offsets
        (local.set $i (i32.const 0))
        (loop $ps
          (call $st (global.get $cnt) (i32.add (local.get $i) (i32.const 1))
            (i32.add (call $ld (global.get $cnt) (i32.add (local.get $i) (i32.const 1)))
                     (call $ld (global.get $cnt) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $ps (i32.lt_u (local.get $i) (i32.const 256))))
        ;; stable scatter
        (local.set $i (i32.const 0))
        (loop $sc
          (local.set $t (call $ld (local.get $src) (local.get $i)))
          (local.set $k (i32.and (i32.const 255) (i32.shr_s (local.get $t) (local.get $shift))))
          (call $st (local.get $dst) (call $ld (global.get $cnt) (local.get $k)) (local.get $t))
          (call $st (global.get $cnt) (local.get $k)
            (i32.add (call $ld (global.get $cnt) (local.get $k)) (i32.const 1)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $sc (i32.lt_s (local.get $i) (local.get $n))))
        ;; swap buffers
        (local.set $t (local.get $src))
        (local.set $src (local.get $dst))
        (local.set $dst (local.get $t))
        (local.set $shift (i32.add (local.get $shift) (i32.const 8)))
        (br $pass)))
    (if (i32.ne (local.get $src) (global.get $data))
      (then
        (local.set $i (i32.const 0))
        (loop $cp
          (call $st (global.get $data) (local.get $i) (call $ld (local.get $src) (local.get $i)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $cp (i32.lt_s (local.get $i) (local.get $n)))))))

  ;; ---- the "engine": structure scan, then radix or quicksort ----
  (func $engine (param $n i32)
    (local $i i32) (local $a i32) (local $b i32) (local $mn i32) (local $mx i32)
    (local $sorted i32) (local $rev i32) (local $j i32) (local $t i32)
    (local.set $sorted (i32.const 1))
    (local.set $rev (i32.const 1))
    (local.set $mn (call $ld (global.get $data) (i32.const 0)))
    (local.set $mx (local.get $mn))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $a (call $ld (global.get $data) (local.get $i)))
        (local.set $b (call $ld (global.get $data) (i32.sub (local.get $i) (i32.const 1))))
        (if (i32.lt_s (local.get $a) (local.get $b)) (then (local.set $sorted (i32.const 0))))
        (if (i32.gt_s (local.get $a) (local.get $b)) (then (local.set $rev (i32.const 0))))
        (if (i32.lt_s (local.get $a) (local.get $mn)) (then (local.set $mn (local.get $a))))
        (if (i32.gt_s (local.get $a) (local.get $mx)) (then (local.set $mx (local.get $a))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (local.get $sorted) (then (return)))
    (if (local.get $rev)
      (then
        (local.set $i (i32.const 0))
        (local.set $j (i32.sub (local.get $n) (i32.const 1)))
        (block $rd
          (loop $rl
            (br_if $rd (i32.ge_s (local.get $i) (local.get $j)))
            (local.set $t (call $ld (global.get $data) (local.get $i)))
            (call $st (global.get $data) (local.get $i) (call $ld (global.get $data) (local.get $j)))
            (call $st (global.get $data) (local.get $j) (local.get $t))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $rl)))
        (return)))
    (if (i32.and
          (i64.lt_s (i64.sub (i64.extend_i32_s (local.get $mx)) (i64.extend_i32_s (local.get $mn)))
                    (i64.mul (i64.extend_i32_s (local.get $n)) (i64.const 5)))
          (i32.ge_s (local.get $mn) (i32.const 0)))
      (then (call $radix (local.get $n) (local.get $mx)))
      (else (call $builtin (local.get $n)))))

  ;; ---- the hybrid ----
  (func $hybrid (param $n i32)
    (local $f i32) (local $m i32) (local $l i32)
    (if (i32.lt_s (local.get $n) (i32.const 10000))
      (then (call $builtin (local.get $n)) (return)))
    (local.set $f (call $ld (global.get $data) (i32.const 0)))
    (local.set $m (call $ld (global.get $data) (i32.shr_u (local.get $n) (i32.const 1))))
    (local.set $l (call $ld (global.get $data) (i32.sub (local.get $n) (i32.const 1))))
    (if (i32.or
          (i32.and (i32.le_s (local.get $f) (local.get $m)) (i32.le_s (local.get $m) (local.get $l)))
          (i32.and (i32.ge_s (local.get $f) (local.get $m)) (i32.ge_s (local.get $m) (local.get $l))))
      (then (call $builtin (local.get $n)))
      (else (call $engine (local.get $n)))))

  ;; ---- benchmark runner ----
  (func (export "_start")
    (local $sc i32) (local $al i32) (local $si i32) (local $n i32) (local $start i32) (local $r i32)
    (local $sum i64) (local $t0 i64) (local $t1 i64)
    ;; header line (stderr)
    (local.set $start (global.get $out))
    (call $put_slot (i32.const 0))
    (call $pad (local.get $start) (i32.const 20))
    (loop $hs
      (call $putc (i32.const 32))
      (local.set $start (global.get $out))
      (call $put_int (i32.load (i32.add (i32.const 576) (i32.shl (local.get $si) (i32.const 2)))))
      (call $pad (local.get $start) (i32.const 10))
      (local.set $si (i32.add (local.get $si) (i32.const 1)))
      (br_if $hs (i32.lt_u (local.get $si) (i32.const 4))))
    (call $putc (i32.const 10))
    (loop $scenes
      (call $putc (i32.const 10))
      (call $put_slot (i32.const 8))
      (call $put_slot (i32.add (i32.const 1) (local.get $sc)))
      (call $put_slot (i32.const 9))
      (call $putc (i32.const 10))
      (local.set $al (i32.const 0))
      (loop $algos
        (local.set $start (global.get $out))
        (call $put_slot (i32.add (i32.const 5) (local.get $al)))
        (call $pad (local.get $start) (i32.const 20))
        (local.set $si (i32.const 0))
        (loop $sizes
          (local.set $n (i32.load (i32.add (i32.const 576) (i32.shl (local.get $si) (i32.const 2)))))
          (call $make_data (local.get $sc) (local.get $n))
          (local.set $sum (call $sum (local.get $n)))
          (local.set $t0 (call $now))
          (if (i32.eqz (local.get $al))
            (then (call $builtin (local.get $n)))
            (else
              (if (i32.eq (local.get $al) (i32.const 1))
                (then (call $engine (local.get $n)))
                (else (call $hybrid (local.get $n))))))
          (local.set $t1 (call $now))
          ;; sorted, same sum as the input, and (after the first algorithm) equal to the first result
          (if (i32.eqz (call $verify (local.get $n) (local.get $sum)))
            (then (i32.store (i32.add (i32.const 640) (i32.shl (local.get $si) (i32.const 2))) (i32.const 1))))
          (if (i32.eqz (local.get $al))
            (then
              (call $save_ref (local.get $si) (local.get $n))
              (i64.store (i32.add (i32.const 608) (i32.shl (local.get $si) (i32.const 3))) (local.get $sum)))
            (else
              (if (i32.eqz (call $same_ref (local.get $si) (local.get $n)))
                (then (i32.store (i32.add (i32.const 640) (i32.shl (local.get $si) (i32.const 2))) (i32.const 1))))))
          (local.set $start (global.get $out))
          (call $put_secs (i64.sub (local.get $t1) (local.get $t0)))
          (call $pad (local.get $start) (i32.const 11))
          (local.set $si (i32.add (local.get $si) (i32.const 1)))
          (br_if $sizes (i32.lt_u (local.get $si) (i32.const 4))))
        (call $putc (i32.const 10))
        (local.set $al (i32.add (local.get $al) (i32.const 1)))
        (br_if $algos (i32.lt_u (local.get $al) (i32.const 3))))
      ;; the result lines of this scenario (stdout)
      (local.set $si (i32.const 0))
      (loop $results
        (local.set $n (i32.load (i32.add (i32.const 576) (i32.shl (local.get $si) (i32.const 2)))))
        (local.set $r (i32.load (i32.add (i32.const 592) (i32.shl (local.get $si) (i32.const 2)))))
        (call $swap)
        (if (i32.load (i32.add (i32.const 640) (i32.shl (local.get $si) (i32.const 2))))
          (then
            (call $put_slot (i32.const 11))
            (call $put_slot (i32.add (i32.const 1) (local.get $sc)))
            (call $putc (i32.const 32))
            (call $put_int (local.get $n))
            (call $putc (i32.const 10))
            (call $swap)
            (call $finish (i32.const 1))))
        (local.set $start (global.get $out))
        (call $put_slot (i32.add (i32.const 1) (local.get $sc)))
        (call $pad (local.get $start) (i32.const 10))
        (call $putc (i32.const 32))
        (call $put_int_r (local.get $n) (i32.const 7))
        (call $put_slot (i32.const 12))
        (call $put_i64 (i64.load (i32.add (i32.const 608) (i32.shl (local.get $si) (i32.const 3)))))
        (call $put_slot (i32.const 13))
        (call $put_int (call $ld (local.get $r) (i32.const 0)))
        (call $put_slot (i32.const 14))
        (call $put_int (call $ld (local.get $r) (i32.sub (local.get $n) (i32.const 1))))
        (call $putc (i32.const 10))
        (call $swap)
        (local.set $si (i32.add (local.get $si) (i32.const 1)))
        (br_if $results (i32.lt_u (local.get $si) (i32.const 4))))
      (local.set $sc (i32.add (local.get $sc) (i32.const 1)))
      (br_if $scenes (i32.lt_u (local.get $sc) (i32.const 4))))
    (call $swap)
    (call $put_slot (i32.const 10))
    (call $putc (i32.const 10))
    (call $swap)
    (call $finish (i32.const 0))))
