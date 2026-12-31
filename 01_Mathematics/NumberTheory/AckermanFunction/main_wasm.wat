;; Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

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

  ;; ---- the algorithm (recursive, as the C solution) ----
  (func $ackermann (param $m i32) (param $n i32) (result i32)
    (if (i32.eqz (local.get $m))
      (then (return (i32.add (local.get $n) (i32.const 1)))))
    (if (i32.eqz (local.get $n))
      (then (return (call $ackermann (i32.sub (local.get $m) (i32.const 1)) (i32.const 1)))))
    (call $ackermann
      (i32.sub (local.get $m) (i32.const 1))
      (call $ackermann (local.get $m) (i32.sub (local.get $n) (i32.const 1)))))

  (func (export "_start") (local $m i32) (local $n i32)
    (block $mdone
      (loop $mloop
        (br_if $mdone (i32.gt_s (local.get $m) (i32.const 4)))
        (local.set $n (i32.const 0))
        (block $ndone
          (loop $nloop
            (br_if $ndone (i32.ge_s (local.get $n) (i32.sub (i32.const 5) (local.get $m))))
            (call $putc (i32.const 65))  ;; A
            (call $putc (i32.const 40))  ;; (
            (call $put_int (local.get $m))
            (call $putc (i32.const 44))  ;; ,
            (call $putc (i32.const 32))  ;; space
            (call $put_int (local.get $n))
            (call $putc (i32.const 41))  ;; )
            (call $putc (i32.const 32))
            (call $putc (i32.const 61))  ;; =
            (call $putc (i32.const 32))
            (call $put_int (call $ackermann (local.get $m) (local.get $n)))
            (call $putc (i32.const 10))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (br $nloop)))
        (local.set $m (i32.add (local.get $m) (i32.const 1)))
        (br $mloop)))
    (call $flush)))
