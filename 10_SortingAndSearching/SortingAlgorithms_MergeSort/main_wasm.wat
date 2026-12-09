;; Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array
  ;;   4096..   output buffer (flushed once at the end)   16384.. bump heap for temp arrays
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 16384))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 10))

  ;; 4, 65, 2, -31, 0, 99, 2, 83, 782, 1  as little-endian i32 values
  (data (i32.const 1024)
    "\04\00\00\00" "\41\00\00\00" "\02\00\00\00" "\e1\ff\ff\ff" "\00\00\00\00"
    "\63\00\00\00" "\02\00\00\00" "\53\00\00\00" "\0e\03\00\00" "\01\00\00\00")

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

  (func $print_array (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 32)))) ;; ' '
        (call $put_int (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))) ;; newline

  ;; ---- the algorithm ----
  (func $merge_sort_rec (param $a i32) (param $b i32) (param $lo i32) (param $hi i32)
    (local $mid i32) (local $i i32) (local $j i32) (local $k i32)
        (if (i32.lt_s (i32.sub (local.get $hi) (local.get $lo)) (i32.const 2))
          (then
                (return)
          ))
        (local.set $mid (i32.div_s (i32.add (local.get $lo) (local.get $hi)) (i32.const 2)))
        (call $merge_sort_rec (local.get $a) (local.get $b) (local.get $lo) (local.get $mid))
        (call $merge_sort_rec (local.get $a) (local.get $b) (local.get $mid) (local.get $hi))
        (local.set $i (local.get $lo))
        (local.set $j (local.get $mid))
        (local.set $k (local.get $lo))
        (block $b0
          (loop $l0
            (br_if $b0 (i32.eqz (i32.lt_s (local.get $k) (local.get $hi))))
                (if (if (result i32) (i32.lt_s (local.get $i) (local.get $mid)) (then (if (result i32) (i32.ge_s (local.get $j) (local.get $hi)) (then (i32.const 1)) (else (i32.le_s (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2)))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $j) (i32.const 2)))))))) (else (i32.const 0)))
                  (then
                        (i32.store (i32.add (local.get $b) (i32.shl (local.get $k) (i32.const 2))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2)))))
                        (local.set $i (i32.add (local.get $i) (i32.const 1)))
                  )
                  (else
                        (i32.store (i32.add (local.get $b) (i32.shl (local.get $k) (i32.const 2))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $j) (i32.const 2)))))
                        (local.set $j (i32.add (local.get $j) (i32.const 1)))
                  ))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $l0)))
        (local.set $k (local.get $lo))
        (block $b1
          (loop $l1
            (br_if $b1 (i32.eqz (i32.lt_s (local.get $k) (local.get $hi))))
                (i32.store (i32.add (local.get $a) (i32.shl (local.get $k) (i32.const 2))) (i32.load (i32.add (local.get $b) (i32.shl (local.get $k) (i32.const 2)))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $l1))))

  (func $merge_sort (param $a i32) (param $n i32)
    (local $b i32)
        (local.set $b (global.get $heap))
        (global.set $heap (i32.add (global.get $heap) (i32.shl (local.get $n) (i32.const 2))))
        (call $merge_sort_rec (local.get $a) (local.get $b) (i32.const 0) (local.get $n)))

  (func (export "_start")
    (call $print_array)
    (call $merge_sort (global.get $arr) (global.get $count))
    (call $print_array)
    (call $flush)))
