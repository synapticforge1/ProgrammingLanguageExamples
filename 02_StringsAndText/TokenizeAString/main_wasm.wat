;; Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the text (23 bytes)
  ;;   2048..   token table: (start, length) pairs of i32, filled by the split
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Hello,How,Are,You,Today")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; split the text at ptr/len on ',' into the token table; returns the token count
  (func $split (param $ptr i32) (param $len i32) (result i32)
    (local $i i32) (local $start i32) (local $n i32)
    (block $done
      (loop $next
        (if (i32.or
              (i32.ge_u (local.get $i) (local.get $len))
              (i32.eq (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 44)))
          (then
            (i32.store (i32.add (i32.const 2048) (i32.mul (local.get $n) (i32.const 8)))
                       (i32.add (local.get $ptr) (local.get $start)))
            (i32.store (i32.add (i32.const 2052) (i32.mul (local.get $n) (i32.const 8)))
                       (i32.sub (local.get $i) (local.get $start)))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (local.set $start (i32.add (local.get $i) (i32.const 1)))))
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; append token $k to the output
  (func $put_token (param $k i32) (local $p i32) (local $e i32)
    (local.set $p (i32.load (i32.add (i32.const 2048) (i32.mul (local.get $k) (i32.const 8)))))
    (local.set $e (i32.add (local.get $p)
      (i32.load (i32.add (i32.const 2052) (i32.mul (local.get $k) (i32.const 8))))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $main (export "_start") (local $n i32) (local $k i32)
    (local.set $n (call $split (i32.const 1024) (i32.const 23)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (local.get $k) (then (call $putc (i32.const 46))))
        (call $put_token (local.get $k))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))
    (call $flush))
)
