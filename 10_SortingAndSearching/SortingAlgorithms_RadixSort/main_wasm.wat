;; Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
;; Written for this collection from the task description (Rosetta Code has no WebAssembly solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array
  ;;   2048..   scratch arrays          4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 10))

  ;; 4, 65, 2, -31, 0, 99, 2, 83, 782, 1  as little-endian i32 values
  (data (i32.const 1024) "\04\00\00\00" "\41\00\00\00" "\02\00\00\00" "\e1\ff\ff\ff" "\00\00\00\00" "\63\00\00\00" "\02\00\00\00" "\53\00\00\00" "\0e\03\00\00" "\01\00\00\00")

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

  (func $swap (param $i i32) (param $j i32) (local $t i32)
    (local.set $t (call $get (local.get $i)))
    (call $set (local.get $i) (call $get (local.get $j)))
    (call $set (local.get $j) (local.get $t)))

  (func $print_array (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 32)))) ;; space
        (call $put_int (call $get (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))) ;; newline

  ;; ---- the algorithm ----
  ;; LSD radix sort (base 10); values are offset by the minimum so negatives work.
  ;; counts live at 2048.. (10 x i32), the temporary output array at 2112..
  (func $radix_sort (local $mn i32) (local $mx i32) (local $e i32) (local $i i32) (local $d i32) (local $v i32)
    (local.set $mn (call $get (i32.const 0)))
    (local.set $mx (local.get $mn))
    (local.set $i (i32.const 1))
    (block $e0
      (loop $l0
        (br_if $e0 (i32.ge_s (local.get $i) (global.get $count)))
        (local.set $v (call $get (local.get $i)))
        (if (i32.lt_s (local.get $v) (local.get $mn)) (then (local.set $mn (local.get $v))))
        (if (i32.gt_s (local.get $v) (local.get $mx)) (then (local.set $mx (local.get $v))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l0)))
    (local.set $e (i32.const 1))
    (block $done
      (loop $pass
        (br_if $done (i32.eqz (i32.div_s (i32.sub (local.get $mx) (local.get $mn)) (local.get $e))))
        ;; clear counts
        (local.set $i (i32.const 0))
        (block $e1
          (loop $l1
            (br_if $e1 (i32.ge_s (local.get $i) (i32.const 10)))
            (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l1)))
        ;; count digits
        (local.set $i (i32.const 0))
        (block $e2
          (loop $l2
            (br_if $e2 (i32.ge_s (local.get $i) (global.get $count)))
            (local.set $d (call $digit (call $get (local.get $i)) (local.get $mn) (local.get $e)))
            (call $bump (local.get $d) (i32.const 1))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l2)))
        ;; prefix sums
        (local.set $i (i32.const 1))
        (block $e3
          (loop $l3
            (br_if $e3 (i32.ge_s (local.get $i) (i32.const 10)))
            (call $bump (local.get $i) (i32.load (i32.add (i32.const 2048) (i32.shl (i32.sub (local.get $i) (i32.const 1)) (i32.const 2)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l3)))
        ;; stable placement, back to front
        (local.set $i (i32.sub (global.get $count) (i32.const 1)))
        (block $e4
          (loop $l4
            (br_if $e4 (i32.lt_s (local.get $i) (i32.const 0)))
            (local.set $v (call $get (local.get $i)))
            (local.set $d (call $digit (local.get $v) (local.get $mn) (local.get $e)))
            (call $bump (local.get $d) (i32.const -1))
            (i32.store
              (i32.add (i32.const 2112) (i32.shl (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $d) (i32.const 2)))) (i32.const 2)))
              (local.get $v))
            (local.set $i (i32.sub (local.get $i) (i32.const 1)))
            (br $l4)))
        ;; copy back
        (local.set $i (i32.const 0))
        (block $e5
          (loop $l5
            (br_if $e5 (i32.ge_s (local.get $i) (global.get $count)))
            (call $set (local.get $i) (i32.load (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l5)))
        (local.set $e (i32.mul (local.get $e) (i32.const 10)))
        (br $pass))))

  (func $digit (param $x i32) (param $mn i32) (param $e i32) (result i32)
    (i32.rem_u (i32.div_u (i32.sub (local.get $x) (local.get $mn)) (local.get $e)) (i32.const 10)))

  (func $bump (param $d i32) (param $by i32) (local $p i32)
    (local.set $p (i32.add (i32.const 2048) (i32.shl (local.get $d) (i32.const 2))))
    (i32.store (local.get $p) (i32.add (i32.load (local.get $p)) (local.get $by))))

  (func (export "_start")
    (call $print_array)
    (call $radix_sort)
    (call $print_array)
    (call $flush)))
