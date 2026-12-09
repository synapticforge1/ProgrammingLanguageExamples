;; Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024..  data   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  ;; 9, 8, 7, 6, 5, 0, 1, 2, 3, 4 at 1024 (original); a working copy lives at 1100
  (data (i32.const 1024) "\09\00\00\00\08\00\00\00\07\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00")
  (data (i32.const 2048) "\5b") ;; "["
  (data (i32.const 2049) "\2c\20") ;; ", "
  (data (i32.const 2051) "\5d\0a") ;; "]\n"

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
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  (func $get (param $i i32) (result i32) (i32.load (i32.add (i32.const 1100) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set (param $i i32) (param $v i32) (i32.store (i32.add (i32.const 1100) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))
  (func $swap (param $a i32) (param $b i32) (local $t i32)
    (local.set $t (call $get (local.get $a)))
    (call $set (local.get $a) (call $get (local.get $b)))
    (call $set (local.get $b) (local.get $t)))

  (func $partition (param $left i32) (param $right i32) (param $pivot i32) (result i32)
    (local $pv i32) (local $store i32) (local $i i32)
    (local.set $pv (call $get (local.get $pivot)))
    (call $swap (local.get $pivot) (local.get $right))
    (local.set $store (local.get $left))
    (local.set $i (local.get $left))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $right)))
        (if (i32.lt_s (call $get (local.get $i)) (local.get $pv))
          (then
            (call $swap (local.get $store) (local.get $i))
            (local.set $store (i32.add (local.get $store) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $swap (local.get $right) (local.get $store))
    (local.get $store))

  ;; k-th smallest (0-based) of the working copy; middle pivot keeps the run deterministic
  (func $select (param $k i32) (result i32)
    (local $left i32) (local $right i32) (local $pn i32) (local $dist i32)
    (local.set $right (i32.const 9))
    (loop $again
      (if (i32.eq (local.get $left) (local.get $right))
        (then (return (call $get (local.get $left)))))
      (local.set $pn (call $partition (local.get $left) (local.get $right)
                        (i32.div_s (i32.add (local.get $left) (local.get $right)) (i32.const 2))))
      (local.set $dist (i32.sub (local.get $pn) (local.get $left)))
      (if (i32.eq (local.get $dist) (local.get $k))
        (then (return (call $get (local.get $pn)))))
      (if (i32.lt_s (local.get $k) (local.get $dist))
        (then (local.set $right (i32.sub (local.get $pn) (i32.const 1))))
        (else
          (local.set $k (i32.sub (i32.sub (local.get $k) (local.get $dist)) (i32.const 1)))
          (local.set $left (i32.add (local.get $pn) (i32.const 1)))))
      (br $again))
    (unreachable))

  (func (export "_start") (local $i i32)
    (call $put_str (i32.const 2048) (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (i32.const 10)))
        (if (i32.gt_s (local.get $i) (i32.const 0)) (then (call $put_str (i32.const 2049) (i32.const 2))))
        (memory.copy (i32.const 1100) (i32.const 1024) (i32.const 40))
        (call $put_int (call $select (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_str (i32.const 2051) (i32.const 2))
    (call $flush)))
