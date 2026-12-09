;; Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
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
  (global $count i32 (i32.const 8))
  (global $beads i32 (i32.const 2048))

  ;; 5, 3, 1, 7, 4, 1, 1, 20
  (data (i32.const 1024)
    "\05\00\00\00" "\03\00\00\00" "\01\00\00\00" "\07\00\00\00"
    "\04\00\00\00" "\01\00\00\00" "\01\00\00\00" "\14\00\00\00")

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

  ;; ---- the algorithm (bead sort on a flat n*max grid of bytes) ----
  (func $bead_sort (local $n i32) (local $mx i32) (local $i i32) (local $j i32) (local $sum i32) (local $v i32)
    (local.set $n (global.get $count))
    (local.set $mx (call $get (i32.const 0)))
    (local.set $i (i32.const 1))
    (block $d0 (loop $l0
      (br_if $d0 (i32.ge_s (local.get $i) (local.get $n)))
      (if (i32.gt_s (call $get (local.get $i)) (local.get $mx))
        (then (local.set $mx (call $get (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l0)))
    ;; mark the beads
    (local.set $i (i32.const 0))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_s (local.get $i) (local.get $n)))
      (local.set $j (i32.const 0))
      (block $d2 (loop $l2
        (br_if $d2 (i32.ge_s (local.get $j) (call $get (local.get $i))))
        (i32.store8
          (i32.add (global.get $beads) (i32.add (i32.mul (local.get $i) (local.get $mx)) (local.get $j)))
          (i32.const 1))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    ;; let the beads fall on each post
    (local.set $j (i32.const 0))
    (block $d3 (loop $l3
      (br_if $d3 (i32.ge_s (local.get $j) (local.get $mx)))
      (local.set $sum (i32.const 0))
      (local.set $i (i32.const 0))
      (block $d4 (loop $l4
        (br_if $d4 (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $sum (i32.add (local.get $sum)
          (i32.load8_u (i32.add (global.get $beads) (i32.add (i32.mul (local.get $i) (local.get $mx)) (local.get $j))))))
        (i32.store8
          (i32.add (global.get $beads) (i32.add (i32.mul (local.get $i) (local.get $mx)) (local.get $j)))
          (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l4)))
      (local.set $i (i32.sub (local.get $n) (local.get $sum)))
      (block $d5 (loop $l5
        (br_if $d5 (i32.ge_s (local.get $i) (local.get $n)))
        (i32.store8
          (i32.add (global.get $beads) (i32.add (i32.mul (local.get $i) (local.get $mx)) (local.get $j)))
          (i32.const 1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l5)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l3)))
    ;; read the rows back
    (local.set $i (i32.const 0))
    (block $d6 (loop $l6
      (br_if $d6 (i32.ge_s (local.get $i) (local.get $n)))
      (local.set $j (i32.const 0))
      (block $d7 (loop $l7
        (br_if $d7 (i32.ge_s (local.get $j) (local.get $mx)))
        (br_if $d7 (i32.eqz (i32.load8_u
          (i32.add (global.get $beads) (i32.add (i32.mul (local.get $i) (local.get $mx)) (local.get $j))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l7)))
      (call $set (local.get $i) (local.get $j))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l6))))

  (func (export "_start")
    (call $print_array)
    (call $bead_sort)
    (call $print_array)
    (call $flush)))
