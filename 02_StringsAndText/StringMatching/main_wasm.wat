;; Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)

  ;; s1 = "abracadabra" (11 bytes at 0), s2 = "abra" (4 bytes at 16)
  (data (i32.const 0) "abracadabra")
  (data (i32.const 16) "abra")
  (data (i32.const 32) " begins with ")            ;; 13 bytes
  (data (i32.const 48) " ends with ")              ;; 11 bytes
  (data (i32.const 64) " contains ")               ;; 10 bytes
  (data (i32.const 80) " at these indices: ")     ;; 19 bytes
  (data (i32.const 112) "True")                    ;; 4 bytes
  (data (i32.const 120) "False")                   ;; 5 bytes
  (data (i32.const 136) " does not contain ")     ;; 18 bytes
  (data (i32.const 160) ", ")                      ;; 2 bytes

  ;; output buffer at 1024; $len is the number of bytes in it
  (global $len (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 1024) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $put_bool (param $b i32)
    (if (local.get $b)
      (then (call $put_str (i32.const 112) (i32.const 4)))
      (else (call $put_str (i32.const 120) (i32.const 5)))))

  (func $flush
    (i32.store (i32.const 4096) (i32.const 1024))
    (i32.store (i32.const 4100) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 4096) (i32.const 1) (i32.const 4104)))
    (global.set $len (i32.const 0)))

  ;; 1 if s2 occurs in s1 starting at pos, else 0
  (func $match_at (param $pos i32) (result i32)
    (local $j i32)
    (if (i32.gt_u (i32.add (local.get $pos) (i32.const 4)) (i32.const 11))
      (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $j) (i32.const 4)))
        (if (i32.ne
              (i32.load8_u (i32.add (local.get $pos) (local.get $j)))
              (i32.load8_u (i32.add (i32.const 16) (local.get $j))))
          (then (return (i32.const 0))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  (func $main (export "_start")
    (local $i i32)
    (local $count i32)
    ;; s1 begins with s2
    (call $put_str (i32.const 0) (i32.const 11))
    (call $put_str (i32.const 32) (i32.const 13))
    (call $put_str (i32.const 16) (i32.const 4))
    (call $putc (i32.const 58))
    (call $putc (i32.const 32))
    (call $put_bool (call $match_at (i32.const 0)))
    (call $putc (i32.const 10))
    ;; s1 ends with s2 (position len(s1) - len(s2) = 7)
    (call $put_str (i32.const 0) (i32.const 11))
    (call $put_str (i32.const 48) (i32.const 11))
    (call $put_str (i32.const 16) (i32.const 4))
    (call $putc (i32.const 58))
    (call $putc (i32.const 32))
    (call $put_bool (call $match_at (i32.const 7)))
    (call $putc (i32.const 10))
    ;; every index where s2 occurs in s1
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 11)))
        (if (call $match_at (local.get $i))
          (then
            (if (i32.eqz (local.get $count))
              (then
                (call $put_str (i32.const 0) (i32.const 11))
                (call $put_str (i32.const 64) (i32.const 10))
                (call $put_str (i32.const 16) (i32.const 4))
                (call $put_str (i32.const 80) (i32.const 19)))
              (else (call $put_str (i32.const 160) (i32.const 2))))
            (call $put_int (local.get $i))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.eqz (local.get $count))
      (then
        (call $put_str (i32.const 0) (i32.const 11))
        (call $put_str (i32.const 136) (i32.const 18))
        (call $put_str (i32.const 16) (i32.const 4))
        (call $putc (i32.const 46))))
    (call $putc (i32.const 10))
    (call $flush))
)
