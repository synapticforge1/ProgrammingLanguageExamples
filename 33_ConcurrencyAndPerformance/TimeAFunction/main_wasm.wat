;; Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: results go to stdout (fd 1); the times, read with clock_time_get, go to stderr (fd 2).
;; Changed (D102): the time is printed in the same form as in the other languages.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result      24..31  clock_time_get result
  ;;   32..63   scratch for int->text
  ;;   1024..   input list (i32 values)   1536..  output list
  ;;   2048..   label strings (data below)
  ;;   4096..   output buffer (flushed after each line)
  ;;   16384..  heap for qsort's lt and ge lists
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 16384))
  (global $reps i32 (i32.const 10000))

  (data (i32.const 2048) "nothing()")            ;; 9 bytes
  (data (i32.const 2064) "identity(1)")          ;; 11 bytes
  (data (i32.const 2080) "pow(2, 30)")           ;; 10 bytes
  (data (i32.const 2096) "qsort(range(")         ;; 12 bytes
  (data (i32.const 2112) " -> ")                ;; 4 bytes
  (data (i32.const 2120) "none")                 ;; 4 bytes
  (data (i32.const 2128) " takes ")              ;; 7 bytes
  (data (i32.const 2136) " microseconds per call") ;; 22 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $end i32)
    (local.set $end (i32.add (local.get $p) (local.get $len)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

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

  ;; write the buffered text to file descriptor $fd and empty the buffer
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the shared functions ----
  (func $nothing)

  (func $identity (param $x i32) (result i32) (local.get $x))

  (func $pow (param $b i32) (param $e i32) (result i32) (local $r i32)
    (local.set $r (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $e)))
        (local.set $r (i32.mul (local.get $r) (local.get $b)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $next)))
    (local.get $r))

  ;; qsort of the n values at $in into $out, as in main_py.py (lt and ge lists live on the heap)
  (func $qsort (param $in i32) (param $n i32) (param $out i32)
    (local $lt i32) (local $ge i32) (local $nl i32) (local $ng i32)
    (local $i i32) (local $p i32) (local $x i32) (local $saved i32)
    (if (i32.le_s (local.get $n) (i32.const 1))
      (then
        (if (i32.eq (local.get $n) (i32.const 1))
          (then (i32.store (local.get $out) (i32.load (local.get $in)))))
        (return)))
    (local.set $saved (global.get $heap))
    (local.set $lt (global.get $heap))
    (local.set $ge (i32.add (local.get $lt) (i32.shl (local.get $n) (i32.const 2))))
    (global.set $heap (i32.add (local.get $ge) (i32.shl (local.get $n) (i32.const 2))))
    (local.set $p (i32.load (local.get $in)))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $x (i32.load (i32.add (local.get $in) (i32.shl (local.get $i) (i32.const 2)))))
        (if (i32.lt_s (local.get $x) (local.get $p))
          (then
            (i32.store (i32.add (local.get $lt) (i32.shl (local.get $nl) (i32.const 2))) (local.get $x))
            (local.set $nl (i32.add (local.get $nl) (i32.const 1))))
          (else
            (i32.store (i32.add (local.get $ge) (i32.shl (local.get $ng) (i32.const 2))) (local.get $x))
            (local.set $ng (i32.add (local.get $ng) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $qsort (local.get $lt) (local.get $nl) (local.get $out))
    (i32.store (i32.add (local.get $out) (i32.shl (local.get $nl) (i32.const 2))) (local.get $p))
    (call $qsort (local.get $ge) (local.get $ng)
      (i32.add (i32.add (local.get $out) (i32.shl (local.get $nl) (i32.const 2))) (i32.const 4)))
    (global.set $heap (local.get $saved)))

  ;; range(n) into the input list
  (func $fill (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; one call of function $which (0 nothing, 1 identity, 2 pow, 3 qsort of range(n)); returns a checksum
  (func $run (param $which i32) (param $n i32) (result i32)
    (if (i32.eq (local.get $which) (i32.const 1))
      (then (return (call $identity (i32.const 1)))))
    (if (i32.eq (local.get $which) (i32.const 2))
      (then (return (call $pow (i32.const 2) (i32.const 30)))))
    (if (i32.eq (local.get $which) (i32.const 3))
      (then
        (call $qsort (i32.const 1024) (local.get $n) (i32.const 1536))
        (return (local.get $n))))
    (call $nothing)
    (i32.const 0))

  ;; ---- text of a call: "nothing()", "identity(1)", "pow(2, 30)" or "qsort(range(N))" ----
  (func $put_label (param $which i32) (param $n i32)
    (if (i32.eq (local.get $which) (i32.const 0))
      (then (call $put_str (i32.const 2048) (i32.const 9))))
    (if (i32.eq (local.get $which) (i32.const 1))
      (then (call $put_str (i32.const 2064) (i32.const 11))))
    (if (i32.eq (local.get $which) (i32.const 2))
      (then (call $put_str (i32.const 2080) (i32.const 10))))
    (if (i32.eq (local.get $which) (i32.const 3))
      (then
        (call $put_str (i32.const 2096) (i32.const 12))
        (call $put_int (local.get $n))
        (call $putc (i32.const 41))
        (call $putc (i32.const 41)))))

  ;; ---- one stdout line: label -> result ----
  (func $print_result (param $which i32) (param $n i32) (local $i i32)
    (call $put_label (local.get $which) (local.get $n))
    (call $put_str (i32.const 2112) (i32.const 4))
    (if (i32.eqz (local.get $which))
      (then (call $put_str (i32.const 2120) (i32.const 4))))
    (if (i32.eq (local.get $which) (i32.const 1))
      (then (call $put_int (call $identity (i32.const 1)))))
    (if (i32.eq (local.get $which) (i32.const 2))
      (then (call $put_int (call $pow (i32.const 2) (i32.const 30)))))
    (if (i32.eq (local.get $which) (i32.const 3))
      (then
        (call $fill (local.get $n))
        (call $qsort (i32.const 1024) (local.get $n) (i32.const 1536))
        (call $putc (i32.const 91)) ;; '['
        (block $done
          (loop $next
            (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
            (if (i32.gt_s (local.get $i) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
            (call $put_int (i32.load (i32.add (i32.const 1536) (i32.shl (local.get $i) (i32.const 2)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $next)))
        (call $putc (i32.const 93)))) ;; ']'
    (call $putc (i32.const 10))
    (call $flush (i32.const 1)))

  ;; ---- one stderr line: microseconds per call with 4 decimals, from clock_time_get (monotonic clock, id 1) ----
  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 24)))
    (i64.load (i32.const 24)))

  (func $print_time (param $which i32) (param $n i32) (local $t0 i64) (local $t1 i64) (local $r i32) (local $sink i32) (local $v i32)
    (call $fill (local.get $n))
    (local.set $t0 (call $now))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $r) (global.get $reps)))
        (local.set $sink (i32.add (local.get $sink) (call $run (local.get $which) (local.get $n))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $next)))
    (local.set $t1 (call $now))
    (call $put_label (local.get $which) (local.get $n))
    (call $put_str (i32.const 2128) (i32.const 7))
    ;; $v: the time per call in units of 0.0001 microseconds (0.1 ns)
    (local.set $v (i32.wrap_i64
      (i64.div_u (i64.mul (i64.sub (local.get $t1) (local.get $t0)) (i64.const 10)) (i64.extend_i32_u (global.get $reps)))))
    (call $put_int (i32.div_u (local.get $v) (i32.const 10000)))
    (call $putc (i32.const 46)) ;; '.'
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $v) (i32.const 1000)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $v) (i32.const 100)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $v) (i32.const 10)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
    (call $put_str (i32.const 2136) (i32.const 22))
    (call $putc (i32.const 10))
    (call $flush (i32.const 2)))

  (func (export "_start") (local $n i32)
    (call $print_result (i32.const 0) (i32.const 0))
    (call $print_time (i32.const 0) (i32.const 0))
    (call $print_result (i32.const 1) (i32.const 0))
    (call $print_time (i32.const 1) (i32.const 0))
    (call $print_result (i32.const 2) (i32.const 0))
    (call $print_time (i32.const 2) (i32.const 0))
    (loop $sizes
      (call $print_result (i32.const 3) (local.get $n))
      (call $print_time (i32.const 3) (local.get $n))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $sizes (i32.lt_s (local.get $n) (i32.const 10))))))
