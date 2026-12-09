;; Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array   2048.. strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 10))

  ;; -31, 0, 1, 2, 2, 4, 65, 83, 99, 782  as little-endian i32 values
  (data (i32.const 1024)
    "\e1\ff\ff\ff" "\00\00\00\00" "\01\00\00\00" "\02\00\00\00" "\02\00\00\00"
    "\04\00\00\00" "\41\00\00\00" "\53\00\00\00" "\63\00\00\00" "\0e\03\00\00")
  (data (i32.const 2048) " is at index ")   ;; 13 bytes
  (data (i32.const 2064) ".\0a")             ;; 2 bytes
  (data (i32.const 2080) " is not found.\0a") ;; 15 bytes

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- array access ----
  (func $get (param $i i32) (result i32)
    (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))

  ;; ---- iterative binary search: index or -1 ----
  (func $bsearch (param $x i32) (result i32)
    (local $i i32) (local $j i32) (local $k i32) (local $v i32)
    (local.set $j (i32.sub (global.get $count) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.gt_s (local.get $i) (local.get $j)))
        (local.set $k (i32.add (local.get $i)
          (i32.div_s (i32.sub (local.get $j) (local.get $i)) (i32.const 2))))
        (local.set $v (call $get (local.get $k)))
        (if (i32.eq (local.get $v) (local.get $x)) (then (return (local.get $k))))
        (if (i32.lt_s (local.get $v) (local.get $x))
          (then (local.set $i (i32.add (local.get $k) (i32.const 1))))
          (else (local.set $j (i32.sub (local.get $k) (i32.const 1)))))
        (br $next)))
    (i32.const -1))

  ;; ---- recursive binary search: index or -1 ----
  (func $bsearch_r (param $x i32) (param $i i32) (param $j i32) (result i32)
    (local $k i32) (local $v i32)
    (if (i32.lt_s (local.get $j) (local.get $i)) (then (return (i32.const -1))))
    (local.set $k (i32.add (local.get $i)
      (i32.div_s (i32.sub (local.get $j) (local.get $i)) (i32.const 2))))
    (local.set $v (call $get (local.get $k)))
    (if (i32.eq (local.get $v) (local.get $x)) (then (return (local.get $k))))
    (if (i32.lt_s (local.get $v) (local.get $x))
      (then (return (call $bsearch_r (local.get $x) (i32.add (local.get $k) (i32.const 1)) (local.get $j)))))
    (call $bsearch_r (local.get $x) (local.get $i) (i32.sub (local.get $k) (i32.const 1))))

  (func $report (param $x i32) (param $idx i32)
    (call $put_int (local.get $x))
    (if (i32.ge_s (local.get $idx) (i32.const 0))
      (then
        (call $put_str (i32.const 2048) (i32.const 13))
        (call $put_int (local.get $idx))
        (call $put_str (i32.const 2064) (i32.const 2)))
      (else
        (call $put_str (i32.const 2080) (i32.const 15)))))

  (func (export "_start")
    (call $report (i32.const 2) (call $bsearch (i32.const 2)))
    (call $report (i32.const 782) (call $bsearch (i32.const 782)))
    (call $report (i32.const 5)
      (call $bsearch_r (i32.const 5) (i32.const 0) (i32.sub (global.get $count) (i32.const 1))))
    (call $report (i32.const -31)
      (call $bsearch_r (i32.const -31) (i32.const 0) (i32.sub (global.get $count) (i32.const 1))))
    (call $flush)))
