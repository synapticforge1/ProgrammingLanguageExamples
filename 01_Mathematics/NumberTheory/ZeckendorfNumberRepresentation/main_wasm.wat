;; Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The Fibonacci table is filled at the start instead of being written out as in main_c.c.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..93   the heading             1024.. the table fib: 65 i64 values
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 64) "Fibonacci digit multipliers: [")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $p) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  ;; prints v right-aligned in width columns
  (func $put_int (param $v i64) (param $width i32)
    (if (i64.ge_u (local.get $v) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $v) (i64.const 10)) (i32.sub (local.get $width) (i32.const 1))))
      (else (call $spaces (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  (func $spaces (param $count i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $count) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $count (i32.sub (local.get $count) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the table 1, 2, 3, 5, 8, ... ----
  (func $fib (param $i i32) (result i64)
    (i64.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3)))))

  (func $set_fib (param $i i32) (param $v i64)
    (i64.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))) (local.get $v)))

  (func $fill_table (local $i i32)
    (call $set_fib (i32.const 0) (i64.const 1))
    (call $set_fib (i32.const 1) (i64.const 2))
    (local.set $i (i32.const 2))
    (loop $next
      (call $set_fib (local.get $i)
        (i64.add (call $fib (i32.sub (local.get $i) (i32.const 1)))
                 (call $fib (i32.sub (local.get $i) (i32.const 2)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $i) (i32.const 64)))))

  ;; ---- the algorithm: bit i of the result stands for fib[i] ----
  (func $fibbinary (param $n i64) (result i64) (local $ret i64) (local $i i32)
    (if (i64.ge_u (local.get $n) (call $fib (i32.const 64)))
      (then (return (i64.const -1)))) ;; FIB_INVALID
    (local.set $i (i32.const 63))
    (loop $next
      (if (i64.ge_u (local.get $n) (call $fib (local.get $i)))
        (then
          (local.set $ret (i64.or (local.get $ret)
            (i64.shl (i64.const 1) (i64.extend_i32_u (local.get $i)))))
          (local.set $n (i64.sub (local.get $n) (call $fib (local.get $i))))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $next (i32.ge_s (local.get $i) (i32.const 0))))
    (local.get $ret))

  ;; prints the bits of n in width columns, with spaces for leading zeroes
  (func $bprint (param $n i64) (param $width i32) (local $b i64)
    (local.set $b (i64.shl (i64.const 1) (i64.extend_i32_u (i32.sub (local.get $width) (i32.const 1)))))
    (loop $next
      (if (i32.and (i64.eq (local.get $b) (i64.const 1)) (i64.eqz (local.get $n)))
        (then (call $putc (i32.const 48)))
        (else
          (if (i64.gt_u (local.get $b) (local.get $n))
            (then (call $putc (i32.const 32)))
            (else (call $putc
              (select (i32.const 49) (i32.const 48)
                (i64.ne (i64.and (local.get $b) (local.get $n)) (i64.const 0))))))))
      (local.set $b (i64.shr_u (local.get $b) (i64.const 1)))
      (br_if $next (i64.ne (local.get $b) (i64.const 0))))
    (call $putc (i32.const 10)))

  ;; the table entries from the first one >= n down to 1
  (func $print_multipliers (param $n i64) (local $i i32)
    (block $found
      (loop $next
        (br_if $found (i64.ge_u (call $fib (local.get $i)) (local.get $n)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_str (i32.const 64) (i32.const 30))
    (loop $next
      (call $put_int (call $fib (local.get $i)) (i32.const 0))
      (if (local.get $i)
        (then
          (call $putc (i32.const 44))   ;; ','
          (call $putc (i32.const 32)))) ;; ' '
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $next (i32.ge_s (local.get $i) (i32.const 0))))
    (call $putc (i32.const 93))   ;; ']'
    (call $putc (i32.const 10)))

  (func (export "_start") (local $i i64)
    (call $fill_table)
    (call $print_multipliers (i64.const 20))
    (loop $next
      (call $put_int (local.get $i) (i32.const 3))
      (call $putc (i32.const 58)) ;; ':'
      (call $putc (i32.const 32))
      (call $bprint (call $fibbinary (local.get $i)) (i32.const 8))
      (local.set $i (i64.add (local.get $i) (i64.const 1)))
      (br_if $next (i64.le_u (local.get $i) (i64.const 20))))
    (call $flush)))
