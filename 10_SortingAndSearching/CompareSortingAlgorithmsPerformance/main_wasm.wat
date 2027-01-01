;; Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
;; Transliterated from main_java.java (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Changed (D102): the times, read with clock_time_get, go to stderr, as in the other languages.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text       64..71  clock_time_get result
  ;;   1024..   working array (up to 300 i32)   2300.. radix output array   3600.. radix counts (10 i32)
  ;;   3700..   shell sort gaps (8 i32)         4000.. title strings
  ;;   4096..   output buffer (flushed after each line)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $tmp i32 (i32.const 2300))
  (global $cnt i32 (i32.const 3600))
  (global $state (mut i32) (i32.const 12345))

  ;; Marcin Ciura's gap sequence: 701, 301, 132, 57, 23, 10, 4, 1
  (data (i32.const 3700)
    "\bd\02\00\00" "\2d\01\00\00" "\84\00\00\00" "\39\00\00\00" "\17\00\00\00" "\0a\00\00\00" "\04\00\00\00" "\01\00\00\00")

  (data (i32.const 4000) "All Ones")    ;; 4000, len 8
  (data (i32.const 4008) "Ascending")   ;; 4008, len 9
  (data (i32.const 4017) "Random")      ;; 4017, len 6
  (data (i32.const 4023) "Bubble")      ;; 4023, len 6
  (data (i32.const 4029) "Insert")      ;; 4029, len 6
  (data (i32.const 4035) "Quick")       ;; 4035, len 5
  (data (i32.const 4040) "Radix")       ;; 4040, len 5
  (data (i32.const 4045) "Shell")       ;; 4045, len 5
  (data (i32.const 4050) " n=")         ;; 4050, len 3
  (data (i32.const 4053) " sorted=")    ;; 4053, len 8
  (data (i32.const 4061) "true")        ;; 4061, len 4
  (data (i32.const 4065) "false")       ;; 4065, len 5
  (data (i32.const 4070) " sum=")       ;; 4070, len 5
  (data (i32.const 4075) "time ")       ;; 4075, len 5
  (data (i32.const 4080) ": ")          ;; 4080, len 2
  (data (i32.const 4082) " us")         ;; 4082, len 3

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

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  ;; write the buffered text to file descriptor $fd and empty the buffer
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; the monotonic clock (id 1) in nanoseconds
  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 64)))
    (i64.load (i32.const 64)))

  ;; ---- array access ----
  (func $get (param $i i32) (result i32)
    (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set (param $i i32) (param $v i32)
    (i32.store (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $swap (param $i i32) (param $j i32) (local $t i32)
    (local.set $t (call $get (local.get $i)))
    (call $set (local.get $i) (call $get (local.get $j)))
    (call $set (local.get $j) (local.get $t)))

  ;; ---- sequences: kind 0 = all ones, 1 = ascending, 2 = random (fixed-seed LCG) ----
  (func $make (param $kind i32) (param $n i32) (local $i i32)
    (global.set $state (i32.const 12345))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.eqz (local.get $kind))
          (then (call $set (local.get $i) (i32.const 1)))
          (else
            (if (i32.eq (local.get $kind) (i32.const 1))
              (then (call $set (local.get $i) (i32.add (local.get $i) (i32.const 1))))
              (else
                (global.set $state
                  (i32.and (i32.add (i32.mul (global.get $state) (i32.const 1103515245)) (i32.const 12345))
                           (i32.const 0x7fffffff)))
                (call $set (local.get $i)
                  (i32.add (i32.const 1)
                    (i32.rem_u (i32.shr_u (global.get $state) (i32.const 8))
                               (i32.mul (i32.const 10) (local.get $n)))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; ---- sorts (all work on the global array, $n elements) ----
  (func $bubble_sort (param $n i32) (local $n2 i32) (local $i i32)
    (block $done
      (loop $pass
        (br_if $done (i32.eqz (local.get $n)))
        (local.set $n2 (i32.const 0))
        (local.set $i (i32.const 1))
        (block $end
          (loop $inner
            (br_if $end (i32.ge_s (local.get $i) (local.get $n)))
            (if (i32.gt_s (call $get (i32.sub (local.get $i) (i32.const 1))) (call $get (local.get $i)))
              (then
                (call $swap (local.get $i) (i32.sub (local.get $i) (i32.const 1)))
                (local.set $n2 (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $inner)))
        (local.set $n (local.get $n2))
        (br $pass))))

  (func $insertion_sort (param $n i32) (local $index i32) (local $value i32) (local $sub i32)
    (local.set $index (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_s (local.get $index) (local.get $n)))
        (local.set $value (call $get (local.get $index)))
        (local.set $sub (i32.sub (local.get $index) (i32.const 1)))
        (block $end
          (loop $inner
            (br_if $end (i32.lt_s (local.get $sub) (i32.const 0)))
            (br_if $end (i32.le_s (call $get (local.get $sub)) (local.get $value)))
            (call $set (i32.add (local.get $sub) (i32.const 1)) (call $get (local.get $sub)))
            (local.set $sub (i32.sub (local.get $sub) (i32.const 1)))
            (br $inner)))
        (call $set (i32.add (local.get $sub) (i32.const 1)) (local.get $value))
        (local.set $index (i32.add (local.get $index) (i32.const 1)))
        (br $outer))))

  (func $quick_rec (param $first i32) (param $last i32) (local $pivot i32) (local $left i32) (local $right i32)
    (if (i32.lt_s (i32.sub (local.get $last) (local.get $first)) (i32.const 1)) (then (return)))
    (local.set $pivot (call $get (i32.add (local.get $first)
      (i32.div_s (i32.sub (local.get $last) (local.get $first)) (i32.const 2)))))
    (local.set $left (local.get $first))
    (local.set $right (local.get $last))
    (block $done
      (loop $outer
        (br_if $done (i32.gt_s (local.get $left) (local.get $right)))
        (block $e1
          (loop $l1
            (br_if $e1 (i32.ge_s (call $get (local.get $left)) (local.get $pivot)))
            (local.set $left (i32.add (local.get $left) (i32.const 1)))
            (br $l1)))
        (block $e2
          (loop $l2
            (br_if $e2 (i32.le_s (call $get (local.get $right)) (local.get $pivot)))
            (local.set $right (i32.sub (local.get $right) (i32.const 1)))
            (br $l2)))
        (if (i32.le_s (local.get $left) (local.get $right))
          (then
            (call $swap (local.get $left) (local.get $right))
            (local.set $left (i32.add (local.get $left) (i32.const 1)))
            (local.set $right (i32.sub (local.get $right) (i32.const 1)))))
        (br $outer)))
    (if (i32.lt_s (local.get $first) (local.get $right))
      (then (call $quick_rec (local.get $first) (local.get $right))))
    (if (i32.lt_s (local.get $left) (local.get $last))
      (then (call $quick_rec (local.get $left) (local.get $last)))))

  (func $quick_sort (param $n i32)
    (call $quick_rec (i32.const 0) (i32.sub (local.get $n) (i32.const 1))))

  (func $radix_sort (param $n i32)
    (local $max i32) (local $exp i32) (local $i i32) (local $t i32) (local $v i32)
    (local.set $max (call $get (i32.const 0)))
    (local.set $i (i32.const 1))
    (block $d0
      (loop $l0
        (br_if $d0 (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.gt_s (call $get (local.get $i)) (local.get $max))
          (then (local.set $max (call $get (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l0)))
    (local.set $exp (i32.const 1))
    (block $done
      (loop $pass
        (br_if $done (i32.le_s (i32.div_s (local.get $max) (local.get $exp)) (i32.const 0)))
        ;; clear counts
        (local.set $i (i32.const 0))
        (block $d1
          (loop $l1
            (br_if $d1 (i32.ge_s (local.get $i) (i32.const 10)))
            (i32.store (i32.add (global.get $cnt) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l1)))
        ;; count digits
        (local.set $i (i32.const 0))
        (block $d2
          (loop $l2
            (br_if $d2 (i32.ge_s (local.get $i) (local.get $n)))
            (local.set $t (i32.rem_s (i32.div_s (call $get (local.get $i)) (local.get $exp)) (i32.const 10)))
            (i32.store (i32.add (global.get $cnt) (i32.shl (local.get $t) (i32.const 2)))
              (i32.add (i32.load (i32.add (global.get $cnt) (i32.shl (local.get $t) (i32.const 2)))) (i32.const 1)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l2)))
        ;; prefix sums
        (local.set $i (i32.const 1))
        (block $d3
          (loop $l3
            (br_if $d3 (i32.ge_s (local.get $i) (i32.const 10)))
            (i32.store (i32.add (global.get $cnt) (i32.shl (local.get $i) (i32.const 2)))
              (i32.add (i32.load (i32.add (global.get $cnt) (i32.shl (local.get $i) (i32.const 2))))
                       (i32.load (i32.add (global.get $cnt) (i32.shl (i32.sub (local.get $i) (i32.const 1)) (i32.const 2))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l3)))
        ;; place, from the back (stable)
        (local.set $i (i32.sub (local.get $n) (i32.const 1)))
        (block $d4
          (loop $l4
            (br_if $d4 (i32.lt_s (local.get $i) (i32.const 0)))
            (local.set $v (call $get (local.get $i)))
            (local.set $t (i32.rem_s (i32.div_s (local.get $v) (local.get $exp)) (i32.const 10)))
            (i32.store (i32.add (global.get $tmp)
                         (i32.shl (i32.sub (i32.load (i32.add (global.get $cnt) (i32.shl (local.get $t) (i32.const 2)))) (i32.const 1)) (i32.const 2)))
                       (local.get $v))
            (i32.store (i32.add (global.get $cnt) (i32.shl (local.get $t) (i32.const 2)))
              (i32.sub (i32.load (i32.add (global.get $cnt) (i32.shl (local.get $t) (i32.const 2)))) (i32.const 1)))
            (local.set $i (i32.sub (local.get $i) (i32.const 1)))
            (br $l4)))
        ;; copy back
        (local.set $i (i32.const 0))
        (block $d5
          (loop $l5
            (br_if $d5 (i32.ge_s (local.get $i) (local.get $n)))
            (call $set (local.get $i) (i32.load (i32.add (global.get $tmp) (i32.shl (local.get $i) (i32.const 2)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l5)))
        (local.set $exp (i32.mul (local.get $exp) (i32.const 10)))
        (br $pass))))

  (func $shell_sort (param $n i32)
    (local $g i32) (local $gap i32) (local $i i32) (local $j i32) (local $temp i32)
    (block $gdone
      (loop $gloop
        (br_if $gdone (i32.ge_s (local.get $g) (i32.const 8)))
        (local.set $gap (i32.load (i32.add (i32.const 3700) (i32.shl (local.get $g) (i32.const 2)))))
        (local.set $i (local.get $gap))
        (block $idone
          (loop $iloop
            (br_if $idone (i32.ge_s (local.get $i) (local.get $n)))
            (local.set $temp (call $get (local.get $i)))
            (local.set $j (local.get $i))
            (block $jdone
              (loop $jloop
                (br_if $jdone (i32.lt_s (local.get $j) (local.get $gap)))
                (br_if $jdone (i32.le_s (call $get (i32.sub (local.get $j) (local.get $gap))) (local.get $temp)))
                (call $set (local.get $j) (call $get (i32.sub (local.get $j) (local.get $gap))))
                (local.set $j (i32.sub (local.get $j) (local.get $gap)))
                (br $jloop)))
            (call $set (local.get $j) (local.get $temp))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $iloop)))
        (local.set $g (i32.add (local.get $g) (i32.const 1)))
        (br $gloop))))

  ;; ---- printing ----
  (func $put_seq_title (param $i i32)
    (if (i32.eqz (local.get $i)) (then (call $put_str (i32.const 4000) (i32.const 8)) (return)))
    (if (i32.eq (local.get $i) (i32.const 1)) (then (call $put_str (i32.const 4008) (i32.const 9)) (return)))
    (call $put_str (i32.const 4017) (i32.const 6)))

  (func $put_sort_title (param $j i32)
    (if (i32.eqz (local.get $j)) (then (call $put_str (i32.const 4023) (i32.const 6)) (return)))
    (if (i32.eq (local.get $j) (i32.const 1)) (then (call $put_str (i32.const 4029) (i32.const 6)) (return)))
    (if (i32.eq (local.get $j) (i32.const 2)) (then (call $put_str (i32.const 4035) (i32.const 5)) (return)))
    (if (i32.eq (local.get $j) (i32.const 3)) (then (call $put_str (i32.const 4040) (i32.const 5)) (return)))
    (call $put_str (i32.const 4045) (i32.const 5)))

  (func (export "_start")
    (local $ni i32) (local $n i32) (local $i i32) (local $j i32) (local $k i32) (local $ok i32) (local $sum i32) (local $t i64)
    (block $ndone
      (loop $nloop
        (br_if $ndone (i32.ge_s (local.get $ni) (i32.const 4)))
        ;; lengths: 1, 10, 100, 300
        (local.set $n (i32.load (i32.add (i32.const 3740) (i32.shl (local.get $ni) (i32.const 2)))))
        (local.set $i (i32.const 0))
        (block $idone
          (loop $iloop
            (br_if $idone (i32.ge_s (local.get $i) (i32.const 3)))
            (local.set $j (i32.const 0))
            (block $jdone
              (loop $jloop
                (br_if $jdone (i32.ge_s (local.get $j) (i32.const 5)))
                (call $make (local.get $i) (local.get $n))
                (local.set $t (call $now))
                (if (i32.eqz (local.get $j)) (then (call $bubble_sort (local.get $n))))
                (if (i32.eq (local.get $j) (i32.const 1)) (then (call $insertion_sort (local.get $n))))
                (if (i32.eq (local.get $j) (i32.const 2)) (then (call $quick_sort (local.get $n))))
                (if (i32.eq (local.get $j) (i32.const 3)) (then (call $radix_sort (local.get $n))))
                (if (i32.eq (local.get $j) (i32.const 4)) (then (call $shell_sort (local.get $n))))
                (local.set $t (i64.sub (call $now) (local.get $t)))
                ;; check sortedness and sum
                (local.set $ok (i32.const 1))
                (local.set $sum (i32.const 0))
                (local.set $k (i32.const 0))
                (block $kdone
                  (loop $kloop
                    (br_if $kdone (i32.ge_s (local.get $k) (local.get $n)))
                    (if (i32.and (i32.gt_s (local.get $k) (i32.const 0))
                                 (i32.gt_s (call $get (i32.sub (local.get $k) (i32.const 1))) (call $get (local.get $k))))
                      (then (local.set $ok (i32.const 0))))
                    (local.set $sum (i32.add (local.get $sum) (call $get (local.get $k))))
                    (local.set $k (i32.add (local.get $k) (i32.const 1)))
                    (br $kloop)))
                (call $put_seq_title (local.get $i))
                (call $putc (i32.const 32))
                (call $put_sort_title (local.get $j))
                (call $put_str (i32.const 4050) (i32.const 3))
                (call $put_int (local.get $n))
                (call $put_str (i32.const 4053) (i32.const 8))
                (if (local.get $ok)
                  (then (call $put_str (i32.const 4061) (i32.const 4)))
                  (else (call $put_str (i32.const 4065) (i32.const 5))))
                (call $put_str (i32.const 4070) (i32.const 5))
                (call $put_int (local.get $sum))
                (call $putc (i32.const 10))
                (call $flush (i32.const 1))
                ;; the time in microseconds, to stderr
                (call $put_str (i32.const 4075) (i32.const 5))
                (call $put_seq_title (local.get $i))
                (call $putc (i32.const 32))
                (call $put_sort_title (local.get $j))
                (call $put_str (i32.const 4050) (i32.const 3))
                (call $put_int (local.get $n))
                (call $put_str (i32.const 4080) (i32.const 2))
                (call $put_int (i32.wrap_i64 (i64.div_u (i64.add (local.get $t) (i64.const 500)) (i64.const 1000))))
                (call $put_str (i32.const 4082) (i32.const 3))
                (call $putc (i32.const 10))
                (call $flush (i32.const 2))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $jloop)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $iloop)))
        (local.set $ni (i32.add (local.get $ni) (i32.const 1)))
        (br $nloop))))

  ;; lengths table: 1, 10, 100, 300
  (data (i32.const 3740) "\01\00\00\00" "\0a\00\00\00" "\64\00\00\00" "\2c\01\00\00"))
