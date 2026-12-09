;; Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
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
  (global $count i32 (i32.const 8))

  ;; 3, 1, 4, 1, 5, 9, 2, 6  as little-endian i32 values
  (data (i32.const 1024) "\03\00\00\00" "\01\00\00\00" "\04\00\00\00" "\01\00\00\00" "\05\00\00\00" "\09\00\00\00" "\02\00\00\00" "\06\00\00\00")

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
  ;; WASI preview 1 has no threads or timers, so the sleeping threads are simulated on a virtual
  ;; clock: every value gets a wake-up time of value*50 ms; the clock repeatedly jumps to the
  ;; earliest pending wake-up time and the value "wakes" and is appended to the result.
  ;; wake times live at 2048.. (-1 = already woken), the result at 2112..
  (func $sleep_sort (local $i i32) (local $k i32) (local $clock i32) (local $best i32) (local $w i32)
    (block $e0
      (loop $l0
        (br_if $e0 (i32.ge_s (local.get $i) (global.get $count)))
        (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))
          (i32.mul (call $get (local.get $i)) (i32.const 50)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l0)))
    (block $done
      (loop $tick
        (br_if $done (i32.ge_s (local.get $k) (global.get $count)))
        ;; find the pending value with the earliest wake-up time
        (local.set $best (i32.const -1))
        (local.set $i (i32.const 0))
        (block $e1
          (loop $l1
            (br_if $e1 (i32.ge_s (local.get $i) (global.get $count)))
            (local.set $w (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
            (if (i32.ge_s (local.get $w) (i32.const 0))
              (then
                (if (i32.or (i32.lt_s (local.get $best) (i32.const 0))
                            (i32.lt_s (local.get $w) (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2))))))
                  (then (local.set $best (local.get $i))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l1)))
        ;; advance the virtual clock to that moment and let the value wake up
        (local.set $clock (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2)))))
        (i32.store (i32.add (i32.const 2112) (i32.shl (local.get $k) (i32.const 2))) (call $get (local.get $best)))
        (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2))) (i32.const -1))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $tick)))
    ;; a = result
    (local.set $i (i32.const 0))
    (block $e2
      (loop $l2
        (br_if $e2 (i32.ge_s (local.get $i) (global.get $count)))
        (call $set (local.get $i) (i32.load (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2))))

  (func (export "_start")
    (call $print_array)
    (call $sleep_sort)
    (call $print_array)
    (call $flush)))
