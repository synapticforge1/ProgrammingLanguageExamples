;; Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. WASM has one linear memory and no allocator of its own, so this
;; writes a small one: a bump "heap" growing up from 16384 (free resets the top), a "stack" growing down from 65536.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec  8..11 written  16..63 int->text scratch  256.. strings  4096..8191 output buffer
  ;;   16384.. heap (grows up)    ..65536 stack (grows down)
  (global $out (mut i32) (i32.const 4096))
  (global $hp (mut i32) (i32.const 16384))
  (global $sp (mut i32) (i32.const 65536))

  (data (i32.const 256) "heap: 10 ints filled with i*i, sum = ")
  (data (i32.const 304) "heap: grown to 11 ints, last = ")
  (data (i32.const 352) ", sum = ")
  (data (i32.const 368) "heap: zeroed 10 ints, sum = ")
  (data (i32.const 400) "stack: 10 ints filled with i*3, sum = ")
  (data (i32.const 448) "released\n")

  ;; ---- allocator ----
  (func $malloc (param $n i32) (result i32) (local $p i32)
    (local.set $p (global.get $hp))
    (global.set $hp (i32.add (global.get $hp) (local.get $n)))
    (local.get $p))
  (func $free (param $p i32) ;; releases the block (and everything allocated after it)
    (global.set $hp (local.get $p)))
  (func $salloc (param $n i32) (result i32)
    (global.set $sp (i32.sub (global.get $sp) (local.get $n)))
    (global.get $sp))
  (func $sfree (param $n i32)
    (global.set $sp (i32.add (global.get $sp) (local.get $n))))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $n)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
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

  ;; ---- array helpers ----
  (func $sum (param $p i32) (param $n i32) (result i32) (local $i i32) (local $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $s (i32.add (local.get $s)
          (i32.load (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $s))

  ;; store i * mul at element i, for i in 0 ..< n  (mul = 0 means i*i)
  (func $fill (param $p i32) (param $n i32) (param $mul i32) (local $i i32) (local $v i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $v (select (i32.mul (local.get $i) (local.get $mul))
                              (i32.mul (local.get $i) (local.get $i))
                              (local.get $mul)))
        (i32.store (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 2))) (local.get $v))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start") (local $a i32) (local $b i32) (local $z i32) (local $st i32)
    ;; heap: malloc 10 ints
    (local.set $a (call $malloc (i32.const 40)))
    (call $fill (local.get $a) (i32.const 10) (i32.const 0))
    (call $put_str (i32.const 256) (i32.const 37))
    (call $put_int (call $sum (local.get $a) (i32.const 10)))
    (call $putc (i32.const 10))

    ;; "realloc": allocate 11 ints, copy the old 10 (memory.copy), free the old block is deferred (bump heap)
    (local.set $b (call $malloc (i32.const 44)))
    (memory.copy (local.get $b) (local.get $a) (i32.const 40))
    (i32.store (i32.add (local.get $b) (i32.const 40)) (i32.const 100))
    (call $put_str (i32.const 304) (i32.const 31))
    (call $put_int (i32.load (i32.add (local.get $b) (i32.const 40))))
    (call $put_str (i32.const 352) (i32.const 8))
    (call $put_int (call $sum (local.get $b) (i32.const 11)))
    (call $putc (i32.const 10))

    ;; calloc: allocate and zero
    (local.set $z (call $malloc (i32.const 40)))
    (memory.fill (local.get $z) (i32.const 0) (i32.const 40))
    (call $put_str (i32.const 368) (i32.const 28))
    (call $put_int (call $sum (local.get $z) (i32.const 10)))
    (call $putc (i32.const 10))

    ;; stack: 10 ints, released by moving the stack pointer back
    (local.set $st (call $salloc (i32.const 40)))
    (call $fill (local.get $st) (i32.const 10) (i32.const 3))
    (call $put_str (i32.const 400) (i32.const 38))
    (call $put_int (call $sum (local.get $st) (i32.const 10)))
    (call $putc (i32.const 10))
    (call $sfree (i32.const 40))

    (call $free (local.get $a)) ;; frees all three heap blocks
    (call $put_str (i32.const 448) (i32.const 9))
    (call $flush)))
