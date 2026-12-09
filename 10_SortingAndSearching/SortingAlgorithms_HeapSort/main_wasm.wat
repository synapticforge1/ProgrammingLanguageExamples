;; Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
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
  (func $sift_down (param $a i32) (param $start i32) (param $last i32)
    (local $root i32) (local $child i32) (local $target i32) (local $swp i32)
        (local.set $root (local.get $start))
        (block $b0
          (loop $l0
            (br_if $b0 (i32.eqz (i32.le_s (i32.add (i32.mul (local.get $root) (i32.const 2)) (i32.const 1)) (local.get $last))))
                (local.set $child (i32.add (i32.mul (local.get $root) (i32.const 2)) (i32.const 1)))
                (local.set $target (local.get $root))
                (if (i32.lt_s (i32.load (i32.add (local.get $a) (i32.shl (local.get $target) (i32.const 2)))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $child) (i32.const 2)))))
                  (then
                        (local.set $target (local.get $child))
                  ))
                (if (if (result i32) (i32.le_s (i32.add (local.get $child) (i32.const 1)) (local.get $last)) (then (i32.lt_s (i32.load (i32.add (local.get $a) (i32.shl (local.get $target) (i32.const 2)))) (i32.load (i32.add (local.get $a) (i32.shl (i32.add (local.get $child) (i32.const 1)) (i32.const 2)))))) (else (i32.const 0)))
                  (then
                        (local.set $target (i32.add (local.get $child) (i32.const 1)))
                  ))
                (if (i32.eq (local.get $target) (local.get $root))
                  (then
                        (return)
                  ))
                (local.set $swp (i32.load (i32.add (local.get $a) (i32.shl (local.get $root) (i32.const 2)))))
                (i32.store (i32.add (local.get $a) (i32.shl (local.get $root) (i32.const 2))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $target) (i32.const 2)))))
                (i32.store (i32.add (local.get $a) (i32.shl (local.get $target) (i32.const 2))) (local.get $swp))
                (local.set $root (local.get $target))
            (br $l0))))

  (func $heap_sort (param $a i32) (param $n i32)
    (local $start i32) (local $last i32) (local $swp i32)
        (local.set $start (i32.div_s (i32.sub (local.get $n) (i32.const 2)) (i32.const 2)))
        (block $b0
          (loop $l0
            (br_if $b0 (i32.eqz (i32.ge_s (local.get $start) (i32.const 0))))
                (call $sift_down (local.get $a) (local.get $start) (i32.sub (local.get $n) (i32.const 1)))
                (local.set $start (i32.sub (local.get $start) (i32.const 1)))
            (br $l0)))
        (local.set $last (i32.sub (local.get $n) (i32.const 1)))
        (block $b1
          (loop $l1
            (br_if $b1 (i32.eqz (i32.gt_s (local.get $last) (i32.const 0))))
                (local.set $swp (i32.load (i32.add (local.get $a) (i32.shl (i32.const 0) (i32.const 2)))))
                (i32.store (i32.add (local.get $a) (i32.shl (i32.const 0) (i32.const 2))) (i32.load (i32.add (local.get $a) (i32.shl (local.get $last) (i32.const 2)))))
                (i32.store (i32.add (local.get $a) (i32.shl (local.get $last) (i32.const 2))) (local.get $swp))
                (local.set $last (i32.sub (local.get $last) (i32.const 1)))
                (call $sift_down (local.get $a) (i32.const 0) (local.get $last))
            (br $l1))))

  (func (export "_start")
    (call $print_array)
    (call $heap_sort (global.get $arr) (global.get $count))
    (call $print_array)
    (call $flush)))
