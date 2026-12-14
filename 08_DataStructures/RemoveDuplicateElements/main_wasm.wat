;; Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the input: 12 elements of 8 bytes (kind i32: 0 = number, 1 = string; value i32:
  ;;            the number, or the character code of the one-letter string)
  ;;   2048..   the unique elements, same layout
  ;;   4096..   output buffer (flushed once at the end)
  (global $olen (mut i32) (i32.const 0))

  ;; 1, 2, 3, 'a', 'b', 'c', 2, 3, 4, 'b', 'c', 'd'
  (data (i32.const 1024)
    "\00\00\00\00\01\00\00\00"
    "\00\00\00\00\02\00\00\00"
    "\00\00\00\00\03\00\00\00"
    "\01\00\00\00\61\00\00\00"
    "\01\00\00\00\62\00\00\00"
    "\01\00\00\00\63\00\00\00"
    "\00\00\00\00\02\00\00\00"
    "\00\00\00\00\03\00\00\00"
    "\00\00\00\00\04\00\00\00"
    "\01\00\00\00\62\00\00\00"
    "\01\00\00\00\63\00\00\00"
    "\01\00\00\00\64\00\00\00")

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 4096) (global.get $olen)) (local.get $c))
    (global.set $olen (i32.add (global.get $olen) (i32.const 1))))

  (func $put_int (param $v i32)
    (local $p i32) (local $q i32)
    (local.set $p (i32.const 63))
    (if (i32.eqz (local.get $v))
      (then (call $putc (i32.const 48)))
      (else
        (block $done
          (loop $digits
            (br_if $done (i32.eqz (local.get $v)))
            (i32.store8 (local.get $p)
              (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
            (local.set $p (i32.sub (local.get $p) (i32.const 1)))
            (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
            (br $digits)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (block $out
          (loop $emit
            (br_if $out (i32.gt_u (local.get $p) (i32.const 63)))
            (call $putc (i32.load8_u (local.get $p)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $emit))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (global.get $olen))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; 1 when element $e of the unique list's first $m entries equals element at address $x
  (func $elem (param $m i32) (param $x i32) (result i32)
    (local $i i32) (local $u i32)
    (block $exit
      (loop $scan
        (br_if $exit (i32.ge_u (local.get $i) (local.get $m)))
        (local.set $u (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 3))))
        (if (i32.and
              (i32.eq (i32.load (local.get $u)) (i32.load (local.get $x)))
              (i32.eq (i32.load offset=4 (local.get $u)) (i32.load offset=4 (local.get $x))))
          (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (i32.const 0))

  (func $main (export "_start")
    (local $i i32) (local $m i32) (local $x i32) (local $u i32)
    ;; keep the first occurrence of each element, in order (O(n^2))
    (block $end
      (loop $next
        (br_if $end (i32.ge_u (local.get $i) (i32.const 12)))
        (local.set $x (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))))
        (if (i32.eqz (call $elem (local.get $m) (local.get $x)))
          (then
            (local.set $u (i32.add (i32.const 2048) (i32.shl (local.get $m) (i32.const 3))))
            (i32.store (local.get $u) (i32.load (local.get $x)))
            (i32.store offset=4 (local.get $u) (i32.load offset=4 (local.get $x)))
            (local.set $m (i32.add (local.get $m) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))

    (call $putc (i32.const 91))
    (local.set $i (i32.const 0))
    (block $done
      (loop $show
        (br_if $done (i32.ge_u (local.get $i) (local.get $m)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (local.set $u (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 3))))
        (if (i32.load (local.get $u))
          (then
            (call $putc (i32.const 39))
            (call $putc (i32.load offset=4 (local.get $u)))
            (call $putc (i32.const 39)))
          (else (call $put_int (i32.load offset=4 (local.get $u)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $show)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10))
    (call $flush)))
