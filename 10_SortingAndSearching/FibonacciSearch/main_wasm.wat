;; Original example from this collection (not a Rosetta Code task): Fibonacci search
;; Transliterated from main_py.py.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the lists (i64)   2048.. strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; The lists and the values to look up, as little-endian i64 values
  ;; 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
  (data (i32.const 1024)
    "\01\00\00\00\00\00\00\00" "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\04\00\00\00\00\00\00\00"
    "\05\00\00\00\00\00\00\00" "\06\00\00\00\00\00\00\00" "\07\00\00\00\00\00\00\00" "\08\00\00\00\00\00\00\00"
    "\09\00\00\00\00\00\00\00" "\0a\00\00\00\00\00\00\00" "\0b\00\00\00\00\00\00\00")
  ;; 6, 1, 11, 0, 12
  (data (i32.const 1152)
    "\06\00\00\00\00\00\00\00" "\01\00\00\00\00\00\00\00" "\0b\00\00\00\00\00\00\00" "\00\00\00\00\00\00\00\00"
    "\0c\00\00\00\00\00\00\00")
  ;; 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31
  (data (i32.const 1216)
    "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\05\00\00\00\00\00\00\00" "\07\00\00\00\00\00\00\00"
    "\0b\00\00\00\00\00\00\00" "\0d\00\00\00\00\00\00\00" "\11\00\00\00\00\00\00\00" "\13\00\00\00\00\00\00\00"
    "\17\00\00\00\00\00\00\00" "\1d\00\00\00\00\00\00\00" "\1f\00\00\00\00\00\00\00")
  ;; 2, 3, 13, 29, 31, 1, 12, 40
  (data (i32.const 1344)
    "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\0d\00\00\00\00\00\00\00" "\1d\00\00\00\00\00\00\00"
    "\1f\00\00\00\00\00\00\00" "\01\00\00\00\00\00\00\00" "\0c\00\00\00\00\00\00\00" "\28\00\00\00\00\00\00\00")

  (data (i32.const 2048) ": index ")              ;; 8 bytes
  (data (i32.const 2064) ": not in the list\0a")   ;; 18 bytes
  (data (i32.const 2096) ", ")                    ;; 2 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i64) (local $p i32)
    (if (i64.lt_s (local.get $v) (i64.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i64.sub (i64.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- small helpers ----
  (func $get (param $lys i32) (param $i i32) (result i64)
    (i64.load (i32.add (local.get $lys) (i32.shl (local.get $i) (i32.const 3)))))

  (func $min (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.lt_s (local.get $a) (local.get $b))))

  ;; ---- Fibonacci search in the n numbers at $lys: index or -1 ----
  (func $fibonacci_search (param $lys i32) (param $n i32) (param $val i64) (result i32)
    (local $fib_m_minus_2 i32) (local $fib_m_minus_1 i32) (local $fib_m i32)
    (local $index i32) (local $i i32) (local $item i64)
    (local.set $fib_m_minus_1 (i32.const 1))
    (local.set $fib_m (i32.add (local.get $fib_m_minus_1) (local.get $fib_m_minus_2)))
    ;; the smallest Fibonacci number that is not below n
    (block $found
      (loop $grow
        (br_if $found (i32.ge_s (local.get $fib_m) (local.get $n)))
        (local.set $fib_m_minus_2 (local.get $fib_m_minus_1))
        (local.set $fib_m_minus_1 (local.get $fib_m))
        (local.set $fib_m (i32.add (local.get $fib_m_minus_1) (local.get $fib_m_minus_2)))
        (br $grow)))
    (local.set $index (i32.const -1))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $fib_m) (i32.const 1)))
        (local.set $i (call $min
          (i32.add (local.get $index) (local.get $fib_m_minus_2))
          (i32.sub (local.get $n) (i32.const 1))))
        (local.set $item (call $get (local.get $lys) (local.get $i)))
        (if (i64.lt_s (local.get $item) (local.get $val))
          (then
            (local.set $fib_m (local.get $fib_m_minus_1))
            (local.set $fib_m_minus_1 (local.get $fib_m_minus_2))
            (local.set $fib_m_minus_2 (i32.sub (local.get $fib_m) (local.get $fib_m_minus_1)))
            (local.set $index (local.get $i)))
          (else
            (if (i64.gt_s (local.get $item) (local.get $val))
              (then
                (local.set $fib_m (local.get $fib_m_minus_2))
                (local.set $fib_m_minus_1 (i32.sub (local.get $fib_m_minus_1) (local.get $fib_m_minus_2)))
                (local.set $fib_m_minus_2 (i32.sub (local.get $fib_m) (local.get $fib_m_minus_1))))
              (else (return (local.get $i))))))
        (br $next)))
    (if (i32.and
          (i32.ne (local.get $fib_m_minus_1) (i32.const 0))
          (i32.lt_s (local.get $index) (i32.sub (local.get $n) (i32.const 1))))
      (then
        (if (i64.eq
              (call $get (local.get $lys) (i32.add (local.get $index) (i32.const 1)))
              (local.get $val))
          (then (return (i32.add (local.get $index) (i32.const 1)))))))
    (i32.const -1))

  ;; ---- report one lookup ----
  (func $show (param $lys i32) (param $n i32) (param $val i64) (local $index i32)
    (local.set $index (call $fibonacci_search (local.get $lys) (local.get $n) (local.get $val)))
    (call $put_int (local.get $val))
    (if (i32.ge_s (local.get $index) (i32.const 0))
      (then
        (call $put_str (i32.const 2048) (i32.const 8))
        (call $put_int (i64.extend_i32_s (local.get $index)))
        (call $putc (i32.const 10)))
      (else
        (call $put_str (i32.const 2064) (i32.const 18)))))

  ;; ---- print the list as [a, b, c] ----
  (func $print_list (param $lys i32) (param $n i32) (local $i i32)
    (call $putc (i32.const 91)) ;; '['
    (loop $next
      (if (local.get $i) (then (call $put_str (i32.const 2096) (i32.const 2))))
      (call $put_int (call $get (local.get $lys) (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $n))))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  ;; ---- print a list, then look up each of the values ----
  (func $run (param $lys i32) (param $n i32) (param $vals i32) (param $count i32) (local $i i32)
    (call $print_list (local.get $lys) (local.get $n))
    (loop $next
      (call $show (local.get $lys) (local.get $n) (call $get (local.get $vals) (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $count)))))

  (func (export "_start")
    (call $run (i32.const 1024) (i32.const 11) (i32.const 1152) (i32.const 5))
    (call $run (i32.const 1216) (i32.const 11) (i32.const 1344) (i32.const 8))
    (call $flush)))
