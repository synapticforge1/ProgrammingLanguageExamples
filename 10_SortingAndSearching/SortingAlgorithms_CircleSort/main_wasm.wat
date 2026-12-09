;; Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array
  ;;   2048..   algorithm scratch       3072.. string constants
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 10))

  ;; 5, -1, 101, -4, 0, 1, 8, 6, 2, 3
  (data (i32.const 1024)
    "\05\00\00\00" "\ff\ff\ff\ff" "\65\00\00\00" "\fc\ff\ff\ff" "\00\00\00\00"
    "\01\00\00\00" "\08\00\00\00" "\06\00\00\00" "\02\00\00\00" "\03\00\00\00")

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

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- array access ----
  (func $get (param $i i32) (result i32)
    (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set (param $i i32) (param $v i32)
    (i32.store (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $print_array (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 32)))) ;; ' '
        (call $put_int (call $get (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))) ;; '\n'

  ;; ---- the algorithm: circle sort on the half-open range [lo, hi) ----
  (func $swap (param $i i32) (param $j i32) (local $t i32)
    (local.set $t (call $get (local.get $i)))
    (call $set (local.get $i) (call $get (local.get $j)))
    (call $set (local.get $j) (local.get $t)))

  (func $circle_inner (param $lo i32) (param $hi i32) (result i32)
    (local $n i32) (local $m i32) (local $i i32) (local $swaps i32)
    (local.set $n (i32.sub (local.get $hi) (local.get $lo)))
    (if (i32.lt_s (local.get $n) (i32.const 2)) (then (return (i32.const 0))))
    (local.set $m (i32.shr_u (local.get $n) (i32.const 1)))
    (block $done (loop $next
      (br_if $done (i32.ge_s (local.get $i) (local.get $m)))
      (if (i32.lt_s
            (call $get (i32.sub (local.get $hi) (i32.add (local.get $i) (i32.const 1))))
            (call $get (i32.add (local.get $lo) (local.get $i))))
        (then
          (call $swap
            (i32.sub (local.get $hi) (i32.add (local.get $i) (i32.const 1)))
            (i32.add (local.get $lo) (local.get $i)))
          (local.set $swaps (i32.add (local.get $swaps) (i32.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $next)))
    (if (i32.and (i32.and (local.get $n) (i32.const 1))
                 (i32.lt_s (call $get (i32.add (local.get $lo) (local.get $m)))
                           (call $get (i32.sub (i32.add (local.get $lo) (local.get $m)) (i32.const 1)))))
      (then
        (call $swap (i32.add (local.get $lo) (local.get $m))
                    (i32.sub (i32.add (local.get $lo) (local.get $m)) (i32.const 1)))
        (local.set $swaps (i32.add (local.get $swaps) (i32.const 1)))))
    (i32.add
      (i32.add (local.get $swaps)
               (call $circle_inner (local.get $lo) (i32.add (local.get $lo) (local.get $m))))
      (call $circle_inner (i32.add (local.get $lo) (local.get $m)) (local.get $hi))))

  (func $sort_array
    (loop $again
      (br_if $again (call $circle_inner (i32.const 0) (global.get $count)))))

  (func (export "_start")
    (call $print_array)
    (call $sort_array)
    (call $print_array)
    (call $flush)))
