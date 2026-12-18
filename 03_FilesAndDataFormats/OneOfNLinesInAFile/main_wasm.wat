;; Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the ten i32 bins
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $bins i32 (i32.const 1024))
  ;; Park-Miller "minstd" generator, the same in every language: state starts at 1.
  (global $state (mut i64) (i64.const 1))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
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

  ;; ---- the generator and the algorithm ----
  (func $irand (param $n i32) (result i32)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (i32.wrap_i64 (i64.rem_u (global.get $state) (i64.extend_i32_u (local.get $n)))))

  (func $one_of_n (param $n i32) (result i32) (local $i i32) (local $r i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.eqz (call $irand (i32.add (local.get $i) (i32.const 1))))
          (then (local.set $r (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $r))

  (func $bump (param $k i32) (local $a i32)
    (local.set $a (i32.add (global.get $bins) (i32.shl (local.get $k) (i32.const 2))))
    (i32.store (local.get $a) (i32.add (i32.load (local.get $a)) (i32.const 1))))

  (func (export "_start") (local $t i32) (local $i i32)
    (block $done
      (loop $trial
        (br_if $done (i32.ge_s (local.get $t) (i32.const 1000000)))
        (call $bump (call $one_of_n (i32.const 10)))
        (local.set $t (i32.add (local.get $t) (i32.const 1)))
        (br $trial)))
    (call $putc (i32.const 91)) ;; '['
    (block $end
      (loop $show
        (br_if $end (i32.ge_s (local.get $i) (i32.const 10)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
        (call $put_int (i32.load (i32.add (global.get $bins) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $show)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))
    (call $flush)))
