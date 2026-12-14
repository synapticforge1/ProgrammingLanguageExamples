;; Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the tree: node k (value k, 1..9) at 1024 + 8*k holds left, right (0 = none)
  ;;   2048..   level-order queue / result (i32 values)
  ;;   2100..   label strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; Node k: left child, right child (as little-endian i32 pairs), k = 0..9 (0 unused)
  ;; 1:(2,3) 2:(4,5) 3:(6,0) 4:(7,0) 5:(0,0) 6:(8,9) 7:(0,0) 8:(0,0) 9:(0,0)
  (data (i32.const 1024)
    "\00\00\00\00" "\00\00\00\00"
    "\02\00\00\00" "\03\00\00\00"
    "\04\00\00\00" "\05\00\00\00"
    "\06\00\00\00" "\00\00\00\00"
    "\07\00\00\00" "\00\00\00\00"
    "\00\00\00\00" "\00\00\00\00"
    "\08\00\00\00" "\09\00\00\00"
    "\00\00\00\00" "\00\00\00\00"
    "\00\00\00\00" "\00\00\00\00"
    "\00\00\00\00" "\00\00\00\00")

  (data (i32.const 2100) "  preorder:")                                      ;; 11 bytes
  (data (i32.const 2112) "   inorder:")                                      ;; 11 bytes
  (data (i32.const 2124) " postorder:")                                      ;; 11 bytes
  (data (i32.const 2136) "levelorder:")                                      ;; 11 bytes
  (data (i32.const 2200) "\0aThe generalisation of function dfs allows:\0a") ;; 44 bytes
  (data (i32.const 2260) "    reverse_preorder:")                            ;; 21 bytes
  (data (i32.const 2300) "The generalisation of function ls allows:\0a")     ;; 42 bytes
  (data (i32.const 2360) "     bottom_up_order:")                            ;; 21 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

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

  ;; print " <value>"
  (func $visit (param $v i32)
    (call $putc (i32.const 32))
    (call $put_int (local.get $v)))

  (func $left (param $n i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $n) (i32.const 3)))))

  (func $right (param $n i32) (result i32)
    (i32.load (i32.add (i32.const 1028) (i32.shl (local.get $n) (i32.const 3)))))

  ;; depth-first traversal. mode 0 = preorder (N L R), 1 = inorder (L N R),
  ;; 2 = postorder (L R N), 3 = reverse preorder (R L N)
  (func $dfs (param $n i32) (param $mode i32)
    (if (i32.eqz (local.get $n)) (then (return)))
    (if (i32.eqz (local.get $mode)) (then (call $visit (local.get $n))))
    (if (i32.eq (local.get $mode) (i32.const 3))
      (then
        (call $dfs (call $right (local.get $n)) (local.get $mode))
        (call $dfs (call $left (local.get $n)) (local.get $mode)))
      (else
        (call $dfs (call $left (local.get $n)) (local.get $mode))
        (if (i32.eq (local.get $mode) (i32.const 1)) (then (call $visit (local.get $n))))
        (call $dfs (call $right (local.get $n)) (local.get $mode))))
    (if (i32.ge_u (local.get $mode) (i32.const 2)) (then (call $visit (local.get $n)))))

  ;; level order: the queue at 2048 is also the result; returns the count
  (func $levelorder (param $root i32) (result i32)
    (local $head i32) (local $count i32) (local $n i32) (local $c i32)
    (i32.store (i32.const 2048) (local.get $root))
    (local.set $count (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $head) (local.get $count)))
        (local.set $n (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $head) (i32.const 2)))))
        (local.set $head (i32.add (local.get $head) (i32.const 1)))
        (local.set $c (call $left (local.get $n)))
        (if (local.get $c)
          (then
            (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $count) (i32.const 2))) (local.get $c))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))))
        (local.set $c (call $right (local.get $n)))
        (if (local.get $c)
          (then
            (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $count) (i32.const 2))) (local.get $c))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))))
        (br $next)))
    (local.get $count))

  (func $main (export "_start") (local $count i32) (local $i i32)
    (call $put_str (i32.const 2100) (i32.const 11))
    (call $dfs (i32.const 1) (i32.const 0))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2112) (i32.const 11))
    (call $dfs (i32.const 1) (i32.const 1))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2124) (i32.const 11))
    (call $dfs (i32.const 1) (i32.const 2))
    (call $putc (i32.const 10))

    (call $put_str (i32.const 2136) (i32.const 11))
    (local.set $count (call $levelorder (i32.const 1)))
    (local.set $i (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $count)))
        (call $visit (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))

    (call $put_str (i32.const 2200) (i32.const 44))
    (call $put_str (i32.const 2260) (i32.const 21))
    (call $dfs (i32.const 1) (i32.const 3))
    (call $putc (i32.const 10))

    (call $put_str (i32.const 2300) (i32.const 42))
    (call $put_str (i32.const 2360) (i32.const 21))
    ;; bottom-up: the level-order queue read backwards
    (local.set $i (local.get $count))
    (block $done2
      (loop $back
        (br_if $done2 (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (call $visit (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
        (br $back)))
    (call $putc (i32.const 10))
    (call $flush)))
