;; Original example from this collection (not a Rosetta Code task): Jump search
;; Transliterated from main_py.py.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the lists (i64 values)   2048.. strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; numbers at 1024: 1, 2, 3, 4, 5, 6, 7, 8, 9
  (data (i32.const 1024)
    "\01\00\00\00\00\00\00\00" "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\04\00\00\00\00\00\00\00"
    "\05\00\00\00\00\00\00\00" "\06\00\00\00\00\00\00\00" "\07\00\00\00\00\00\00\00" "\08\00\00\00\00\00\00\00"
    "\09\00\00\00\00\00\00\00")
  ;; the values to look up in numbers, at 1152: 5, 1, 9, 0, 10
  (data (i32.const 1152)
    "\05\00\00\00\00\00\00\00" "\01\00\00\00\00\00\00\00" "\09\00\00\00\00\00\00\00" "\00\00\00\00\00\00\00\00"
    "\0a\00\00\00\00\00\00\00")
  ;; primes at 1280: 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31
  (data (i32.const 1280)
    "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\05\00\00\00\00\00\00\00" "\07\00\00\00\00\00\00\00"
    "\0b\00\00\00\00\00\00\00" "\0d\00\00\00\00\00\00\00" "\11\00\00\00\00\00\00\00" "\13\00\00\00\00\00\00\00"
    "\17\00\00\00\00\00\00\00" "\1d\00\00\00\00\00\00\00" "\1f\00\00\00\00\00\00\00")
  ;; the values to look up in primes, at 1408: 2, 3, 13, 29, 31, 1, 12, 40
  (data (i32.const 1408)
    "\02\00\00\00\00\00\00\00" "\03\00\00\00\00\00\00\00" "\0d\00\00\00\00\00\00\00" "\1d\00\00\00\00\00\00\00"
    "\1f\00\00\00\00\00\00\00" "\01\00\00\00\00\00\00\00" "\0c\00\00\00\00\00\00\00" "\28\00\00\00\00\00\00\00")

  (data (i32.const 2048) ": index ")             ;; 8 bytes
  (data (i32.const 2064) ": not in the list\0a") ;; 18 bytes
  (data (i32.const 2096) ", ")                   ;; 2 bytes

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- list access: element i of the list at address $lys ----
  (func $get (param $lys i32) (param $i i64) (result i64)
    (i64.load (i32.add (local.get $lys) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 3)))))

  (func $min (param $x i64) (param $y i64) (result i64)
    (select (local.get $x) (local.get $y) (i64.lt_s (local.get $x) (local.get $y))))

  ;; ---- jump search: index or -1 ----
  (func $jump_search (param $lys i32) (param $len i64) (param $val i64) (result i64)
    (local $jump i64) (local $left i64) (local $right i64) (local $i i64) (local $found i64)
    (local.set $jump (i64.trunc_f64_s (f64.sqrt (f64.convert_i64_s (local.get $len)))))
    ;; jump ahead while the block from left to right ends below val
    (block $done
      (loop $next
        (br_if $done (i64.ge_s (local.get $left) (local.get $len)))
        (local.set $found (call $get (local.get $lys) (local.get $left)))
        (br_if $done (i64.gt_s (local.get $found) (local.get $val)))
        (local.set $right (call $min
          (i64.sub (local.get $len) (i64.const 1))
          (i64.add (local.get $left) (local.get $jump))))
        (br_if $done (i32.and
          (i64.le_s (local.get $found) (local.get $val))
          (i64.ge_s (call $get (local.get $lys) (local.get $right)) (local.get $val))))
        (local.set $left (i64.add (local.get $left) (local.get $jump)))
        (br $next)))
    (if (i64.ge_s (local.get $left) (local.get $len)) (then (return (i64.const -1))))
    (if (i64.gt_s (call $get (local.get $lys) (local.get $left)) (local.get $val))
      (then (return (i64.const -1))))
    (local.set $right (call $min (i64.sub (local.get $len) (i64.const 1)) (local.get $right)))
    ;; look at each number of the block
    (local.set $i (local.get $left))
    (block $end
      (loop $scan
        (br_if $end (i64.gt_s (local.get $i) (local.get $right)))
        (local.set $found (call $get (local.get $lys) (local.get $i)))
        (br_if $end (i64.gt_s (local.get $found) (local.get $val)))
        (if (i64.eq (local.get $found) (local.get $val)) (then (return (local.get $i))))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br $scan)))
    (i64.const -1))

  (func $show (param $lys i32) (param $len i64) (param $val i64) (local $index i64)
    (local.set $index (call $jump_search (local.get $lys) (local.get $len) (local.get $val)))
    (call $put_int (local.get $val))
    (if (i64.ge_s (local.get $index) (i64.const 0))
      (then
        (call $put_str (i32.const 2048) (i32.const 8))
        (call $put_int (local.get $index))
        (call $putc (i32.const 10)))
      (else
        (call $put_str (i32.const 2064) (i32.const 18)))))

  (func $print_list (param $lys i32) (param $len i64) (local $i i64)
    (call $putc (i32.const 91)) ;; '['
    (loop $next
      (if (i64.gt_s (local.get $i) (i64.const 0))
        (then (call $put_str (i32.const 2096) (i32.const 2))))
      (call $put_int (call $get (local.get $lys) (local.get $i)))
      (local.set $i (i64.add (local.get $i) (i64.const 1)))
      (br_if $next (i64.lt_s (local.get $i) (local.get $len))))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  ;; print the list, then look up each of the $count values at address $vals
  (func $search_all (param $lys i32) (param $len i64) (param $vals i32) (param $count i64) (local $i i64)
    (call $print_list (local.get $lys) (local.get $len))
    (loop $next
      (call $show (local.get $lys) (local.get $len) (call $get (local.get $vals) (local.get $i)))
      (local.set $i (i64.add (local.get $i) (i64.const 1)))
      (br_if $next (i64.lt_s (local.get $i) (local.get $count)))))

  (func (export "_start")
    (call $search_all (i32.const 1024) (i64.const 9) (i32.const 1152) (i64.const 5))
    (call $search_all (i32.const 1280) (i64.const 11) (i32.const 1408) (i64.const 8))
    (call $flush)))
